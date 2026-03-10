part of 'forward_team_leave_bloc.dart';

@immutable
sealed class ForwardTeamLeaveEvent {}

class ForwardTeamLeave extends ForwardTeamLeaveEvent{
  final String leaveId;

  ForwardTeamLeave({
    required this.leaveId,
  });
}