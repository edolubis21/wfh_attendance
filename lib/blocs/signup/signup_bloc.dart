import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wfh_attendance/repositories/auth_repository.dart';
import 'signup_event.dart';
import 'signup_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  final AuthRepository authRepository;

  SignUpBloc(this.authRepository) : super(const SignUpState()) {
    on<SignUpSubmitted>((event, emit) async {
      emit(state.copyWith(status: SignUpStatus.loading));
      try {
        final user = await authRepository.register(
          name: event.name,
          email: event.email,
          password: event.password,
        );
        emit(state.copyWith(status: SignUpStatus.success, user: user));
      } catch (e) {
        print(e.toString());
        emit(state.copyWith(status: SignUpStatus.failure, error: e.toString()));
      }
    });
  }
}
