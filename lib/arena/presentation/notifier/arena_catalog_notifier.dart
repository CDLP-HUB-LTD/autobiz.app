import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/arena_request.dart';
import '../model/arena_response.dart';
import '../repository/arena_repository.dart';
import 'arena_catalog_state.dart';

final arenaCatalogNotifierProvider = NotifierProvider.autoDispose
    .family<ArenaCatalogNotifier, ArenaCatalogState, Object>(
      ArenaCatalogNotifier.new,
    );

final arenaSummaryProvider = FutureProvider.autoDispose
    .family<ArenaReply, String>(
      (ref, domain) => ref
          .watch(arenaRepositoryProvider)
          .call(ArenaRequest('get_arena_summary', domain: domain)),
    );

final arenaCampaignProvider = FutureProvider.autoDispose<ArenaReply>(
  (ref) => ref
      .watch(arenaRepositoryProvider)
      .call(const ArenaRequest('get_campaign')),
);

class ArenaCatalogNotifier
    extends AutoDisposeFamilyNotifier<ArenaCatalogState, Object> {
  int _generation = 0;

  @override
  ArenaCatalogState build(Object arg) {
    ref.onDispose(() => _generation++);
    return const ArenaCatalogState();
  }

  Future<Object?> load(
    ArenaRequest request, {
    required bool cursor,
    bool more = false,
  }) async {
    final previous = state;
    if (more && previous.loadState != LoadState.success) return null;

    final generation = ++_generation;
    final page = more ? previous.page + 1 : 1;
    state = more
        ? ArenaCatalogState(
            loadState: LoadState.loadmore,
            page: previous.page,
            data: previous.data,
            items: previous.items,
          )
        : const ArenaCatalogState(loadState: LoadState.loading);

    try {
      final reply = await ref
          .read(arenaRepositoryProvider)
          .call(
            ArenaRequest(
              request.command,
              process: request.process,
              domain: request.domain,
              fields: {
                ...request.fields,
                if (cursor)
                  'cursor': more
                      ? arenaMap(previous.data['pagination'])['next_cursor']
                      : ''
                else
                  'page': page,
              },
            ),
          );
      if (generation != _generation) return null;
      state = ArenaCatalogState(
        loadState: LoadState.success,
        page: page,
        data: reply.data,
        items: [if (more) ...previous.items, ...arenaRows(reply.data['items'])],
      );
    } catch (error) {
      if (generation != _generation) return null;
      if (more) {
        state = previous;
        return error;
      }
      state = ArenaCatalogState(loadState: LoadState.error, error: error);
    }
    return null;
  }
}
