part of 'team_reimbursement_bloc.dart';

@immutable
sealed class TeamReimbursementEvent {}

class FetchTeamReimbursement extends TeamReimbursementEvent {}

class ApproveTeamReimbursement extends TeamReimbursementEvent {
  final String reimbursementId;
  final String approveAmount;

  ApproveTeamReimbursement(
      {required this.reimbursementId, required this.approveAmount});
}

class RejectTeamReimbursement extends TeamReimbursementEvent {
  final String reimbursementId;

  RejectTeamReimbursement({required this.reimbursementId});
}

class ForwardTeamReimbursement extends TeamReimbursementEvent {
  final String reimbursementId;

  ForwardTeamReimbursement({required this.reimbursementId});
}
