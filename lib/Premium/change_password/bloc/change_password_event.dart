part of 'change_password_bloc.dart';

@immutable
sealed class ChangePasswordEvent {}

class ChangePassword extends ChangePasswordEvent {
  final String email;
  // ignore: non_constant_identifier_names
  final String old_password;
  // ignore: non_constant_identifier_names
  final String new_password;
  final String confirm_password;

  // ignore: non_constant_identifier_names
  ChangePassword(
      // ignore: non_constant_identifier_names
      {required this.email,
      required this.old_password,
      required this.new_password,
      required this.confirm_password});
}
