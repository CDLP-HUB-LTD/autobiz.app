import 'package:autobiz_app/utils/enums.dart';

import '../model/arena_response.dart';

class ArenaCatalogState {
  const ArenaCatalogState({
    this.loadState = LoadState.idle,
    this.page = 1,
    this.data = const {},
    this.items = const [],
    this.error,
  });

  final LoadState loadState;
  final int page;
  final ArenaData data;
  final List<ArenaData> items;
  final Object? error;
}
