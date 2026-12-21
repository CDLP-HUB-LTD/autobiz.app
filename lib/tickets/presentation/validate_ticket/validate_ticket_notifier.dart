import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_repository.dart';
import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_state.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ValidateTicketNotifier extends AutoDisposeNotifier<ValidateTicketState> {
  ValidateTicketNotifier();

  late final ValidateTicketRepository _validateTicketRepository;

  @override
  ValidateTicketState build() {
    _validateTicketRepository = ref.read(validateTicketRepositoryProvider);
    return ValidateTicketState.initial();
  }

  Future<void> validateTicket({
    required void Function(String message) onSuccess,
    required ValidateTicketRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(validateTicketState: LoadState.loading);

    try {
      final value = await _validateTicketRepository.validateTicket(data);

      // Check if the status is false - this means validation failed
      if (value.status == false) {
        state = state.copyWith(
          validateTicketState: LoadState.idle,
          errorMessage: value.serverMessage ?? 'Failed to validate ticket',
        );
        onError(value.serverMessage ?? 'Failed to validate ticket');
        return;
      }

      // Success case
      state = state.copyWith(
        validateTicketState: LoadState.success,
        validateTicketResponse: value.data, // This is now Data type
        errorMessage: null,
      );

      onSuccess(value.serverMessage ?? 'Ticket validated successfully');
    } catch (e) {
      state = state.copyWith(
        validateTicketState: LoadState.idle,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      onError(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}

final validateTicketNotifierProvider =
    NotifierProvider.autoDispose<ValidateTicketNotifier, ValidateTicketState>(
      ValidateTicketNotifier.new,
    );
