import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class CreateTicketState {
  CreateTicketState({
    required this.createTicketState,
    required this.createTicketResponse,
    this.errorMessage,
  });

  final LoadState createTicketState;
  final Data? createTicketResponse; // Changed to Data
  final String? errorMessage;

  factory CreateTicketState.initial() {
    return CreateTicketState(
      createTicketState: LoadState.idle,
      createTicketResponse:
          null, // Changed to null since Data doesn't have empty constructor
      errorMessage: null,
    );
  }

  CreateTicketState copyWith({
    LoadState? createTicketState,
    Data? createTicketResponse, // Matches the field type
    String? errorMessage,
  }) {
    return CreateTicketState(
      createTicketState: createTicketState ?? this.createTicketState,
      createTicketResponse: createTicketResponse ?? this.createTicketResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
