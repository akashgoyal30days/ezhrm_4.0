part of 'delete_team_leave_bloc.dart';

@immutable
sealed class DeleteTeamLeaveEvent {}

class DeleteTeamLeave extends DeleteTeamLeaveEvent {
  final String leaveId;
  final String approvedAt;

  DeleteTeamLeave({
    required this.leaveId,
    required this.approvedAt,
  });
}