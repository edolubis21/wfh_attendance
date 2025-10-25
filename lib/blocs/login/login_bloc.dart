import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:wfh_attendance/models/user_model.dart';
import 'package:wfh_attendance/repositories/auth_repository.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends HydratedBloc<LoginEvent, LoginState> {
  final AuthRepository authRepository;

  LoginBloc(this.authRepository) : super(const LoginState()) {
    on<LoginSubmitted>((event, emit) async {
      emit(state.copyWith(status: LoginStatus.loading));
      try {
        final user = await authRepository.login(
          email: event.email,
          password: event.password,
        );
        emit(state.copyWith(status: LoginStatus.success, user: user));
      } catch (e) {
        emit(state.copyWith(status: LoginStatus.failure, error: e.toString()));
      }
    });
  }

  @override
  LoginState? fromJson(Map<String, dynamic> json) {
    try {
      return LoginState(
        status: LoginStatus.values[json['status'] ?? 0],
        user: json['user'] != null
            ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
            : null,
      );
    } catch (e) {
      print('Error restoring LoginState: $e');
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(LoginState state) {
    try {
      return {
        'status': state.status.index,
        'user': state.user?.toJson(),
      };
    } catch (e) {
      print('Error saving LoginState: $e');
      return null;
    }
  }
}
