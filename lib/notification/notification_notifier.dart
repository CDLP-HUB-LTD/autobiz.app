import 'dart:async';
import 'dart:convert';

import 'package:autobiz_app/notification/app_notification.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart'
    as login;
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

String? _inboxKey(login.Data? user) {
  if (user == null || user.restrictedPushOnly) return null;
  final id = user.confirmUserId?.trim();
  if (id != null && id.isNotEmpty) return 'notifications.v2.id.$id';
  final name = user.username?.trim();
  return name == null || name.isEmpty ? null : 'notifications.v2.name.$name';
}

Future<void> syncPushToken(Dio dio, String token, login.Data user) async {
  if (token.isEmpty || user.apiKey?.isNotEmpty != true) return;
  await dio.post<Object>(
    autobizMobileEndpoint,
    data: {
      'process': user.restrictedPushOnly ? 'au_mobile_auth' : 'au_mobile_user',
      'cmd': user.restrictedPushOnly
          ? 'set_push_notification'
          : 'update_device_token',
      'device_id': token,
    },
    options: Options(headers: {'Authorization': 'Bearer ${user.apiKey}'}),
  );
}

final pushTokenSyncProvider = Provider.autoDispose<void>((ref) {
  final user = ref.watch(loginScreenNotifierProvider).loginScreenResponse?.data;
  if (Firebase.apps.isEmpty || user == null) return;
  final dio = ref.watch(apiDioProvider);
  final subscription = FirebaseMessaging.instance.onTokenRefresh.listen((
    token,
  ) async {
    try {
      await syncPushToken(dio, token, user);
    } catch (_) {
      // Login submits the current token again when the session is renewed.
    }
  });
  ref.onDispose(subscription.cancel);
});

const int _maxStored = 100;

AppNotification _fromMessage(RemoteMessage message) {
  final title =
      message.notification?.title ?? message.data['title']?.toString();
  final body = message.notification?.body ?? message.data['body']?.toString();

  return AppNotification(
    id: message.messageId ?? DateTime.now().microsecondsSinceEpoch.toString(),
    title: (title == null || title.isEmpty) ? 'Notification' : title,
    body: body ?? '',
    receivedAt: message.sentTime ?? DateTime.now(),
    data: message.data.map((k, v) => MapEntry(k, v.toString())),
  );
}

Future<List<AppNotification>> _loadStored(String? key) async {
  if (key == null) return [];
  final prefs = await SharedPreferences.getInstance();
  // Pick up anything written by the background isolate.
  await prefs.reload();
  final raw = prefs.getString(key);
  if (raw == null || raw.isEmpty) return [];
  try {
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  } catch (_) {
    return [];
  }
}

Future<void> _saveStored(String? key, List<AppNotification> items) async {
  if (key == null) return;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(key, jsonEncode(items.map((e) => e.toJson()).toList()));
}

Future<void> storeBackgroundNotification(RemoteMessage message) async {
  final storage = SecureStorage();
  if ((await storage.getUserApiKey())?.isNotEmpty != true) return;
  final key = _inboxKey((await storage.getLoginResponse())?.data);
  if (key == null) return;
  final items = await _loadStored(key);
  final incoming = _fromMessage(message);
  if (items.any((e) => e.id == incoming.id)) return;
  items.insert(0, incoming);
  await _saveStored(key, items.take(_maxStored).toList());
}

class NotificationsNotifier extends AutoDisposeNotifier<List<AppNotification>> {
  String? _key;
  int _generation = 0;
  bool _initialized = false;
  final List<StreamSubscription<RemoteMessage>> _subs = [];

  @override
  List<AppNotification> build() {
    _key = ref.watch(
      loginScreenNotifierProvider.select(
        (s) => _inboxKey(s.loginScreenResponse?.data),
      ),
    );
    ref.onDispose(() {
      _generation++;
      _initialized = false;
      for (final s in _subs) {
        s.cancel();
      }
      _subs.clear();
    });
    return [];
  }

  /// Loads saved notifications and starts listening for new ones.
  /// Safe to call more than once.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    final generation = _generation;
    await reload();
    if (generation != _generation || Firebase.apps.isEmpty || _key == null) {
      return;
    }

    _subs.add(FirebaseMessaging.onMessage.listen(_handle));
    _subs.add(FirebaseMessaging.onMessageOpenedApp.listen(_handle));

    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null && generation == _generation) await _handle(initial);
  }

  Future<void> reload() async {
    final generation = _generation;
    final items = await _loadStored(_key);
    if (generation == _generation) state = items;
  }

  Future<void> _handle(RemoteMessage message) async {
    final incoming = _fromMessage(message);
    if (state.any((e) => e.id == incoming.id)) return;
    final updated = [incoming, ...state].take(_maxStored).toList();
    state = updated;
    await _saveStored(_key, updated);
  }

  Future<void> markAsRead(String id) async {
    final updated = [
      for (final n in state) n.id == id ? n.copyWith(isRead: true) : n,
    ];
    state = updated;
    await _saveStored(_key, updated);
  }

  Future<void> markAllAsRead() async {
    final updated = [for (final n in state) n.copyWith(isRead: true)];
    state = updated;
    await _saveStored(_key, updated);
  }

  Future<void> delete(String id) async {
    final updated = state.where((n) => n.id != id).toList();
    state = updated;
    await _saveStored(_key, updated);
  }

  Future<void> clearAll() async {
    state = [];
    await _saveStored(_key, []);
  }
}

final notificationsProvider =
    NotifierProvider.autoDispose<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

final unreadNotificationsCountProvider = Provider.autoDispose<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.isRead).length;
});
