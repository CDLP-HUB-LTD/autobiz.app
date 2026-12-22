import 'dart:math';

typedef ArenaData = Map<String, dynamic>;

const arena = 'au_mobile_arena';
const arenaDeals = 'au_mobile_arena_deals';
const arenaBooking = 'au_mobile_arena_booking';

class ArenaReply {
  const ArenaReply(this.data, this.message);
  final ArenaData data;
  final String message;
}

class ArenaException implements Exception {
  const ArenaException(
    this.message, {
    this.uncertain = false,
    this.terminal = false,
    this.reference,
  });
  final String message;
  final bool uncertain;
  final bool terminal;
  final String? reference;

  @override
  String toString() => message;
}

ArenaData arenaMap(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : const {};

List<ArenaData> arenaRows(Object? value) =>
    value is List ? value.whereType<Map>().map(arenaMap).toList() : const [];

num? arenaNumber(Object? value) {
  final number = num.tryParse(value?.toString() ?? '');
  return number != null && number.isFinite ? number : null;
}

String arenaText(Object? value) => value?.toString().trim() ?? '';

String arenaRequestId() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
