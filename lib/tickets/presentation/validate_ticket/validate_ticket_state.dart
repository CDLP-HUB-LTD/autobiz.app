import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class ValidateTicketState {
  final LoadState validateTicketState;
  final Data? validateTicketResponse;
  final String? errorMessage;

  ValidateTicketState({
    required this.validateTicketState,
    this.validateTicketResponse,
    this.errorMessage,
  });

  factory ValidateTicketState.initial() =>
      ValidateTicketState(validateTicketState: LoadState.idle);

  ValidateTicketState copyWith({
    LoadState? validateTicketState,
    Data? validateTicketResponse,
    String? errorMessage,
  }) {
    return ValidateTicketState(
      validateTicketState: validateTicketState ?? this.validateTicketState,
      validateTicketResponse:
          validateTicketResponse ?? this.validateTicketResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
