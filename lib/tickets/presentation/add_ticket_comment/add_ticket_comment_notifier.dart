import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_repository.dart';
import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_request.dart';
import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_state.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddTicketCommentNotifier
    extends AutoDisposeNotifier<AddTicketCommentState> {
  AddTicketCommentNotifier();

  late final AddTicketCommentRepository _addTicketCommentRepository;

  @override
  AddTicketCommentState build() {
    _addTicketCommentRepository = ref.read(addTicketCommentRepositoryProvider);
    return AddTicketCommentState.initial();
  }

  Future<void> addTicketComment({
    required void Function(String message) onSuccess,
    required AddTicketCommentRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(addTicketCommentState: LoadState.loading);

    try {
      final value = await _addTicketCommentRepository.addTicketComment(data);

      // Fixed: Use value.serverMessage instead of value.data?.serverMessage
      if (!value.status) {
        throw Exception(value.serverMessage ?? 'Failed to add comment');
      }

      state = state.copyWith(
        addTicketCommentState: LoadState.success,
        addTicketCommentResponse: value.data,
      );

      // Fixed: Use value.serverMessage for success message
      onSuccess(value.serverMessage ?? 'Comment added successfully');
    } catch (e) {
      // Call error callback
      onError(e.toString().replaceFirst('Exception: ', ''));

      state = state.copyWith(addTicketCommentState: LoadState.idle);
    }
  }
}

final addTicketCommentNotifierProvider =
    NotifierProvider.autoDispose<
      AddTicketCommentNotifier,
      AddTicketCommentState
    >(AddTicketCommentNotifier.new);
