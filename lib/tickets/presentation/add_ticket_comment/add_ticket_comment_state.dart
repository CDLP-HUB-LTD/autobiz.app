import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class AddTicketCommentState {
  AddTicketCommentState({
    required this.addTicketCommentState,
    required this.addTicketCommentResponse,
    this.errorMessage,
  });

  final LoadState addTicketCommentState;
  final AddTicketCommentResponse? addTicketCommentResponse;
  final String? errorMessage;
  factory AddTicketCommentState.initial() {
    return AddTicketCommentState(
      addTicketCommentState: LoadState.idle,
      addTicketCommentResponse: AddTicketCommentResponse(),
      errorMessage: null,
    );
  }
  AddTicketCommentState copyWith({
    LoadState? addTicketCommentState,
    AddTicketCommentResponse? addTicketCommentResponse,
    String? errorMessage,
  }) {
    return AddTicketCommentState(
      addTicketCommentState:
          addTicketCommentState ?? this.addTicketCommentState,
      addTicketCommentResponse:
          addTicketCommentResponse ?? this.addTicketCommentResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
