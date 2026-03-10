part of 'approve_team_leave_bloc.dart';

@immutable
sealed class ApproveTeamLeaveState {}

final class ApproveTeamLeaveInitial extends ApproveTeamLeaveState {}

final class ApproveTeamLeaveLoading extends ApproveTeamLeaveState{}

final class ApproveTeamLeaveSuccess extends ApproveTeamLeaveState{
  final String message;

  ApproveTeamLeaveSuccess({required this.message});
}

final class ApproveTeamLeaveFailure extends ApproveTeamLeaveState{
  final String errorMessage;

  ApproveTeamLeaveFailure({required this.errorMessage});
}

