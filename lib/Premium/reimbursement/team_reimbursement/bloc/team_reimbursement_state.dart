part of 'team_reimbursement_bloc.dart';

@immutable
sealed class TeamReimbursementState {}

class TeamReimbursementInitial extends TeamReimbursementState {}

class TeamReimbursementLoading extends TeamReimbursementState {}

class TeamReimbursementSuccess extends TeamReimbursementState {
  final List<dynamic> reimbursementRequests;

  TeamReimbursementSuccess({required this.reimbursementRequests});
}

class TeamReimbursementFailure extends TeamReimbursementState {
  final String errorMessage;

  TeamReimbursementFailure({required this.errorMessage});
}

class TeamReimbursementActionLoading extends TeamReimbursementState {}

class TeamReimbursementActionSuccess extends TeamReimbursementState {
  final String message;

  TeamReimbursementActionSuccess({required this.message});
}

class TeamReimbursementActionFailure extends TeamReimbursementState {
  final String errorMessage;

  TeamReimbursementActionFailure({required this.errorMessage});
}
