part of 'approve_team_leave_bloc.dart';

@immutable
sealed class ApproveTeamLeaveEvent {}

class ApproveTeamLeave extends ApproveTeamLeaveEvent{
  final String leaveId;
  final String approvedAt;

  ApproveTeamLeave({
    required this.leaveId,
    required this.approvedAt,
  });
}