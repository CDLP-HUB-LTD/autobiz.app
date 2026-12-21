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

  // FIXED: Remove status parameter to fetch ALL tickets
  Future<void> listTickets({int page = 1}) async {
    state = state.copyWith(listTicketsState: LoadState.loading);

    // Don't send status parameter - fetch all tickets
    final data = ListTicketsRequest(
      process: "au_mobile_ticket",
      cmd: "list_tickets",
      page: page,
      perPage: 20,
    );

    try {
      final response = await _listTicketsRepository.listTickets(data);

      // Extract the actual ListTicketsResponse from BaseResponse
      final ListTicketsResponse value = response.data!;

      // Check if the API call was successful
      if (value.status == false || value.data == null) {
        throw Exception(value.serverMessage ?? 'Failed to fetch tickets data');
      }

      // Access tickets through the proper chain: value.data.tickets
      final TicketsData ticketsData = value.data!;
      final int ticketCount = ticketsData.tickets?.length ?? 0;

      print('✅ Fetched $ticketCount tickets from API');

      // Debug: Print all ticket statuses
      final tickets = ticketsData.tickets;
      if (tickets != null) {
        for (final ticket in tickets) {
          print(
            '📋 API returned ticket: ${ticket.title} - Status: ${ticket.status}',
          );
        }
      }

      // Success case - update state with the full ListTicketsResponse
      state = state.copyWith(
        listTicketsState: LoadState.idle,
        listTicketsResponse: value,
        errorMessage: null,
      );
    } catch (e) {
      print('❌ Error fetching tickets: $e');
      // Error case - update state with error
      state = state.copyWith(
        listTicketsState: LoadState.idle,
        errorMessage: e.toString(),
        listTicketsResponse: null,
      );
    }
  }
}

// CORRECT - keeps state across tab switches
final listTicketsNotifierProvider =
    NotifierProvider<ListTicketsNotifier, ListTicketsState>(
      ListTicketsNotifier.new,
    );
