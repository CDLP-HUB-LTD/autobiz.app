import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_repository.dart';
import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_state.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateTicketNotifier extends AutoDisposeNotifier<CreateTicketState> {
  CreateTicketNotifier();

  late final CreateTicketRepository _createTicketRepository;

  @override
  CreateTicketState build() {
    _createTicketRepository = ref.read(createTicketRepositoryProvider);
    return CreateTicketState.initial();
  }

  Future<void> createTicket({
    required void Function(String message) onSuccess,
    required CreateTicketRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(createTicketState: LoadState.loading);

    try {
      final value = await _createTicketRepository.createTicket(data);

      // value is now BaseResponse<Data>
      if (value.status == false) {
        throw Exception(value.serverMessage ?? 'Failed to create ticket');
      }

      state = state.copyWith(
        createTicketState: LoadState.success,
        createTicketResponse: value.data, // This is now Data type
      );

      onSuccess(value.serverMessage ?? 'Ticket created successfully');
    } catch (e) {
      onError(e.toString().replaceFirst('Exception: ', ''));
      state = state.copyWith(createTicketState: LoadState.idle);
    }
  }
}

final createTicketNotifierProvider =
    NotifierProvider.autoDispose<CreateTicketNotifier, CreateTicketState>(
      CreateTicketNotifier.new,
    );
