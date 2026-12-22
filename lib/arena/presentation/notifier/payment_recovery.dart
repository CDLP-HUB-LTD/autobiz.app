import 'dart:convert';

import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../model/arena_request.dart';
import '../model/arena_response.dart';
import '../repository/arena_repository.dart';

final paymentOwnerProvider = Provider.autoDispose<String>((ref) {
  final account = ref
      .watch(loginScreenNotifierProvider)
      .loginScreenResponse
      ?.data;
  return account?.confirmUserId?.trim().isNotEmpty == true
      ? 'id:${account!.confirmUserId}'
      : account?.username?.trim() ?? '';
});

final paymentRecoveryProvider = StateNotifierProvider.autoDispose
    .family<PaymentRecovery, Map<String, String>, String>((ref, domain) {
      return PaymentRecovery(
        ref.watch(arenaRepositoryProvider),
        ref.watch(paymentOwnerProvider),
        domain,
      );
    });

/// Only actions backed by PHP mobile_purchase_request::run can be queried.
class PaymentRecovery extends StateNotifier<Map<String, String>> {
  PaymentRecovery(this.repository, String owner, this.domain)
    : _key = owner.isEmpty
          ? null
          : 'arena.pending.${base64Url.encode(utf8.encode(jsonEncode([owner, domain.toLowerCase()])))}',
      super(const {}) {
    _ready = _restore();
  }

  static const actions = {
    'purchase_catalog_item',
    'purchase_mtn_share',
    'purchase_hosting',
    'purchase_capacity_addon',
    'pay_installment',
    'subscribe_plan',
    'pay_invoice',
  };
  static const _storage = FlutterSecureStorage();
  final ArenaRepository repository;
  final String domain;
  final String? _key;
  late final Future<void> _ready;
  Future<void> get ready => _ready;
  bool _busy = false;
  bool _unavailable = false;

  Future<void> _restore() async {
    if (_key == null) return;
    try {
      final raw = await _storage.read(key: _key);
      if (raw != null && mounted) {
        state = Map<String, String>.from(jsonDecode(raw) as Map);
      }
    } catch (_) {
      _unavailable = true;
    }
  }

  Future<void> _save(Map<String, String> entries) async {
    if (_key == null || _unavailable) {
      throw const ArenaException(
        'Unable to access payment references. Sign in again before paying.',
      );
    }
    try {
      await _storage.write(key: _key, value: jsonEncode(entries));
    } catch (_) {
      throw const ArenaException(
        'Unable to save the payment reference. Check your wallet before trying again.',
      );
    }
    if (mounted) state = entries;
  }

  Future<ArenaReply> pay(ArenaRequest request) async {
    await _ready;
    if (!mounted || _busy) {
      throw const ArenaException('Another payment is in progress.');
    }
    final command = request.command;
    // A pending item should not prevent purchases of unrelated items.
    final action = command == 'purchase_catalog_item'
        ? "${request.fields['item_type']} · ${request.fields['item_code']}"
        : command;
    if (state.containsKey(action)) {
      throw const ArenaException(
        'Check the previous payment before starting another.',
      );
    }
    final id = arenaText(
      request.fields['request_id'] ?? request.fields['idempotency_token'],
    );
    if (!actions.contains(command) || id.isEmpty || request.domain != domain) {
      throw const ArenaException('Invalid payment details.');
    }
    _busy = true;
    try {
      await _save({...state, action: id});
      if (!mounted) throw const ArenaException('Payment cancelled.');
      final ArenaReply reply;
      try {
        reply = await repository.call(request);
      } on ArenaException catch (error) {
        if (mounted && !error.uncertain) {
          await _remove(action);
        } else if (mounted && error.reference != null) {
          await _save({...state, action: error.reference!});
        }
        rethrow;
      }
      if (mounted) await _remove(action);
      return reply;
    } finally {
      _busy = false;
    }
  }

  Future<void> _remove(String action) => _save({...state}..remove(action));

  Future<ArenaReply> check(String action) async {
    await _ready;
    if (!mounted || _busy || state[action] == null) {
      throw const ArenaException(
        'Please wait for the current request to finish.',
      );
    }
    _busy = true;
    try {
      final reply = await repository.call(
        ArenaRequest(
          'get_payment_request',
          domain: domain,
          fields: {'request_id': state[action]},
        ),
      );
      if (mounted) await _remove(action);
      return reply;
    } on ArenaException catch (error) {
      if (mounted && error.terminal) await _remove(action);
      rethrow;
    } finally {
      _busy = false;
    }
  }
}
