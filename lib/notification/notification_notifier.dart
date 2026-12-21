import 'dart:async';
import 'dart:convert';

import 'package:autobiz_app/notification/app_notification.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _storageKey = 'app_notifications_v1';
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

Future<List<AppNotification>> _loadStored() async {
  final prefs = await SharedPreferences.getInstance();
  // Pick up anything written by the background isolate.
  await prefs.reload();
  final raw = prefs.getString(_storageKey);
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

Future<void> _saveStored(List<AppNotification> items) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    _storageKey,
    jsonEncode(items.map((e) => e.toJson()).toList()),
  );
}

/// Call this from your FirebaseMessaging background handler so messages that
/// arrive while the app is in the background are still saved.
///
/// Example:
/// ```dart
/// @pragma('vm:entry-point')
/// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
///   await Firebase.initializeApp();
///   await storeBackgroundNotification(message);
/// }
/// ```
Future<void> storeBackgroundNotification(RemoteMessage message) async {
  final items = await _loadStored();
  final incoming = _fromMessage(message);
  if (items.any((e) => e.id == incoming.id)) return;
  items.insert(0, incoming);
  await _saveStored(items.take(_maxStored).toList());
}

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  bool _initialized = false;
  final List<StreamSubscription<RemoteMessage>> _subs = [];

  @override
  List<AppNotification> build() {
    ref.onDispose(() {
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

    await reload();
    if (Firebase.apps.isEmpty) return;

    _subs.add(FirebaseMessaging.onMessage.listen(_handle));
    _subs.add(FirebaseMessaging.onMessageOpenedApp.listen(_handle));

    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) await _handle(initial);
  }

  Future<void> reload() async {
    state = await _loadStored();
  }

  Future<void> _handle(RemoteMessage message) async {
    final incoming = _fromMessage(message);
    if (state.any((e) => e.id == incoming.id)) return;
    final updated = [incoming, ...state].take(_maxStored).toList();
    state = updated;
    await _saveStored(updated);
  }

  Future<void> markAsRead(String id) async {
    final updated = [
      for (final n in state) n.id == id ? n.copyWith(isRead: true) : n,
    ];
    state = updated;
    await _saveStored(updated);
  }

  Future<void> markAllAsRead() async {
    final updated = [for (final n in state) n.copyWith(isRead: true)];
    state = updated;
    await _saveStored(updated);
  }

  Future<void> delete(String id) async {
    final updated = state.where((n) => n.id != id).toList();
    state = updated;
    await _saveStored(updated);
  }

  Future<void> clearAll() async {
    state = [];
    await _saveStored([]);
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

final unreadNotificationsCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.isRead).length;
});
