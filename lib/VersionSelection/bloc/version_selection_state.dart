part of 'version_selection_bloc.dart';

@immutable
abstract class VersionSelectionState {}

class VersionSelectionInitial extends VersionSelectionState {}

class VersionSelectionLoading extends VersionSelectionState {}

class VersionSelectionSuccess extends VersionSelectionState {
  final String version; // 'old', 'new', 'both'
  final bool isSocialLogin;

  VersionSelectionSuccess(this.version, {this.isSocialLogin = false});
}

class VersionSelectionFailure extends VersionSelectionState {
  final String error;

  VersionSelectionFailure(this.error);
}
