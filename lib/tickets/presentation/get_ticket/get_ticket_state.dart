import 'package:autobiz_app/tickets/presentation/get_ticket/get_ticket_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class GetTicketDetailsState {
  GetTicketDetailsState({
    required this.getTicketDetailsState,
    required this.getTicketDetailsResponse,
    this.errorMessage,
  });

  final LoadState getTicketDetailsState;
  final GetTicketDetailsResponse? getTicketDetailsResponse;
  final String? errorMessage;
  factory GetTicketDetailsState.initial() {
    return GetTicketDetailsState(
      getTicketDetailsState: LoadState.idle,
      getTicketDetailsResponse: GetTicketDetailsResponse(),
      errorMessage: null,
    );
  }
  GetTicketDetailsState copyWith({
    LoadState? getTicketDetailsState,
    GetTicketDetailsResponse? getTicketDetailsResponse,
    String? errorMessage,
  }) {
    return GetTicketDetailsState(
      getTicketDetailsState:
          getTicketDetailsState ?? this.getTicketDetailsState,
      getTicketDetailsResponse:
          getTicketDetailsResponse ?? this.getTicketDetailsResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
