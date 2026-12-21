import 'package:autobiz_app/tickets/presentation/get_ticket/get_ticket_repository.dart';
import 'package:autobiz_app/tickets/presentation/get_ticket/get_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/get_ticket/get_ticket_state.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GetTicketDetailsNotifier
    extends AutoDisposeNotifier<GetTicketDetailsState> {
  GetTicketDetailsNotifier();

  late final GetTicketDetailsRepository _getTicketDetailsRepository;

  @override
  GetTicketDetailsState build() {
    _getTicketDetailsRepository = ref.read(getTicketDetailsRepositoryProvider);
    return GetTicketDetailsState.initial();
  }

  Future<void> getTicketDetails({required int ticketId}) async {
    state = state.copyWith(getTicketDetailsState: LoadState.loading);

    final data = GetTicketDetailsRequest(
      process: "au_mobile_ticket",
      cmd: "get_ticket_details",
      ticketId: ticketId,
    );

    try {
      final value = await _getTicketDetailsRepository.getTicketDetails(data);

      // Check if the API call was successful
      if (value.status == false || value.data == null) {
        throw Exception(value.data?.serverMessage ?? 'Failed to get ticket');
      }

      // Success case - update state with the response data
      state = state.copyWith(
        getTicketDetailsState: LoadState.idle,
        getTicketDetailsResponse: value.data,
        errorMessage: null, // Clear any previous errors
      );
    } catch (e) {
      // Error case - update state with error
      state = state.copyWith(
        getTicketDetailsState: LoadState.idle,
        errorMessage: e.toString(),
        getTicketDetailsResponse: null, // Clear previous data on error
      );
    }
  }
}

final getTicketDetailsNotifierProvider =
    NotifierProvider.autoDispose<
      GetTicketDetailsNotifier,
      GetTicketDetailsState
    >(GetTicketDetailsNotifier.new);
