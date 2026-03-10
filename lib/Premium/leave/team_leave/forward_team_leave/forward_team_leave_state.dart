part of 'forward_team_leave_bloc.dart';

@immutable
sealed class ForwardTeamLeaveState {}

final class ForwardTeamLeaveInitial extends ForwardTeamLeaveState {}

class ForwardTeamLeaveLoading extends ForwardTeamLeaveState {}

class ForwardTeamLeaveSuccess extends ForwardTeamLeaveState{
  final String message;

  ForwardTeamLeaveSuccess({required this.message});
}

class ForwardTeamLeaveFailure extends ForwardTeamLeaveState {
  final String errorMessage;

  ForwardTeamLeaveFailure({required this.errorMessage});
}
