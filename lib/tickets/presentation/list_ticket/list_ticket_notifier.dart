import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_repository.dart';
import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_response.dart';
import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_state.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ListTicketsNotifier extends Notifier<ListTicketsState> {
  ListTicketsNotifier();
  late final ListTicketsRepository _listTicketsRepository;

  @override
  ListTicketsState build() {
    _listTicketsRepository = ref.read(listTicketsRepositoryProvider);
    return ListTicketsState.initial();
  }

  int _request = 0;
  Future<void> listTickets({int page = 1}) async {
    final more = page > 1;
    final previous = state.listTicketsResponse?.data;
    if (more &&
        (state.listTicketsState != LoadState.idle ||
            previous?.pagination?.page != page - 1)) {
      return;
    }
    final request = ++_request;
    state = more
        ? state.copyWith(listTicketsState: LoadState.loadmore)
        : ListTicketsState(listTicketsState: LoadState.loading);
    try {
      final response = await _listTicketsRepository.listTickets(
        ListTicketsRequest(
          process: 'au_mobile_ticket',
          cmd: 'list_tickets',
          page: page,
          perPage: 20,
        ),
      );
      if (request != _request) return;
      final value = response.data;
      final data = value?.data;
      if (value == null ||
          value.status == false ||
          data == null ||
          (more && data.pagination?.page != page)) {
        throw StateError('Could not load tickets');
      }
      final ids = <Object>{};
      state = ListTicketsState(
        listTicketsState: LoadState.idle,
        listTicketsResponse: more
            ? ListTicketsResponse(
                status: true,
                data: TicketsData(
                  pagination: data.pagination,
                  trueResponse: data.trueResponse,
                  tickets: [
                    for (final ticket in [
                      ...?previous?.tickets,
                      ...?data.tickets,
                    ])
                      if (ids.add(ticket.id ?? ticket.ticketNumber ?? ticket))
                        ticket,
                  ],
                ),
              )
            : value,
      );
    } catch (error) {
      if (request == _request) {
        state = state.copyWith(
          listTicketsState: LoadState.idle,
          errorMessage: error.toString(),
        );
      }
    }
  }
}

final listTicketsNotifierProvider =
    NotifierProvider<ListTicketsNotifier, ListTicketsState>(
      ListTicketsNotifier.new,
    );
