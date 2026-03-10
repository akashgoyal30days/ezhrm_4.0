part of 'delete_team_leave_bloc.dart';

@immutable
sealed class DeleteTeamLeaveState {}

final class DeleteTeamLeaveInitial extends DeleteTeamLeaveState {}

class DeleteTeamLeaveLoading extends DeleteTeamLeaveState {}

class DeleteTeamLeaveSuccess extends DeleteTeamLeaveState{
  final String message;

  DeleteTeamLeaveSuccess({required this.message});
}

class DeleteTeamLeaveFailure extends DeleteTeamLeaveState {
  final String errorMessage;

  DeleteTeamLeaveFailure({required this.errorMessage});
}

