import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class ListTicketsState {
  ListTicketsState({
    required this.listTicketsState,
    this.listTicketsResponse,
    this.errorMessage,
  });

  final LoadState listTicketsState;
  final ListTicketsResponse? listTicketsResponse;
  final String? errorMessage;

  factory ListTicketsState.initial() {
    return ListTicketsState(
      listTicketsState: LoadState.idle,
      listTicketsResponse: null,
    );
  }

  ListTicketsState copyWith({
    LoadState? listTicketsState,
    ListTicketsResponse? listTicketsResponse,
    String? errorMessage,
  }) {
    return ListTicketsState(
      listTicketsState: listTicketsState ?? this.listTicketsState,
      listTicketsResponse: listTicketsResponse ?? this.listTicketsResponse,
      errorMessage: errorMessage,
    );
  }
}
