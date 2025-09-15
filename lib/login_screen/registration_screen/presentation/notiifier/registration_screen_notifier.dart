import 'package:autobiz_app/login_screen/registration_screen/presentation/model/registration_screen_request.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/notiifier/registration_screen_state.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/repository/registration_screen_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegistrationScreenNotifier
    extends AutoDisposeNotifier<RegistrationScreenState> {
  RegistrationScreenNotifier();

  late final RegistrationScreenRepository _registrationScreenRepository;

  @override
  RegistrationScreenState build() {
    _registrationScreenRepository = ref.read(
      registrationScreenRepositoryProvider,
    );
    return RegistrationScreenState.initial();
  }

  Future<void> registrationScreen({
    required void Function(String message) onSuccess,
    required RegistrationScreenRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(registrationScreenState: LoadState.loading);

    try {
      final value = await _registrationScreenRepository.registrationScreen(
        data,
      );
      if (!value.status) {
        throw value.data?.errorData ??
            'Registration failed'; // Use an error message property or a default string
      }
      state = state.copyWith(
        registrationScreenState: LoadState.success,
        registrationScreenResponse: value.data,
      );

      onSuccess(value.data?.serverMessage ?? ' Registration successful');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(registrationScreenState: LoadState.idle);
    }
  }
}

final registrationScreenNotifierProvider =
    NotifierProvider.autoDispose<
      RegistrationScreenNotifier,
      RegistrationScreenState
    >(RegistrationScreenNotifier.new);
