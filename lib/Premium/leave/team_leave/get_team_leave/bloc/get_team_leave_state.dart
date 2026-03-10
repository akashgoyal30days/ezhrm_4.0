part of 'get_team_leave_bloc.dart';

@immutable
sealed class GetTeamLeaveState {}

final class GetTeamLeaveInitial extends GetTeamLeaveState {}

class GetTeamLeaveLoading extends GetTeamLeaveState {}

class GetTeamLeaveSuccess extends GetTeamLeaveState{
  final List<Map<String, dynamic>> leaveRequests;

  GetTeamLeaveSuccess({required this.leaveRequests});
}

class GetTeamLeaveFailure extends GetTeamLeaveState {
  final String errorMessage;

  GetTeamLeaveFailure({required this.errorMessage});
}

