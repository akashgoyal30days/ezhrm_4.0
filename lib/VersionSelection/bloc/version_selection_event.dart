part of 'version_selection_bloc.dart';

@immutable
abstract class VersionSelectionEvent {}

class CheckEmailVersion extends VersionSelectionEvent {
  final String email;
  final bool isSocialLogin;

  CheckEmailVersion(this.email, {this.isSocialLogin = false});
}
