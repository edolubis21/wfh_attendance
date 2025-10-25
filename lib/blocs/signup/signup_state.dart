import 'package:equatable/equatable.dart';
import 'package:wfh_attendance/models/user_model.dart';

enum SignUpStatus { initial, loading, success, failure }

class SignUpState extends Equatable {
  final SignUpStatus status;
  final UserModel? user;
  final String? error;

  const SignUpState({
    this.status = SignUpStatus.initial,
    this.user,
    this.error,
  });

  SignUpState copyWith({
    SignUpStatus? status,
    UserModel? user,
    String? error,
  }) {
    return SignUpState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, user, error];
}
