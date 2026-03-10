part of 'attendance_history_bloc.dart';

@immutable
sealed class AttendanceHistoryEvent {}

class FetchAttendanceHistory extends AttendanceHistoryEvent {}

class FetchTeamAttendanceHistory extends AttendanceHistoryEvent {
  final String month;
  final String year;

  FetchTeamAttendanceHistory({required this.month, required this.year});
}

class FetchTeamPendingAttendanceRequest extends AttendanceHistoryEvent {}

class FetchTeamPendingPastAttendanceRequest extends AttendanceHistoryEvent {}

class ProcessAttendanceRequest extends AttendanceHistoryEvent {
  final String employeeId;
  final String status;
  final String attendanceId;

  ProcessAttendanceRequest({required this.employeeId, required this.status, required this.attendanceId});
}

class ProcessTeamAttendanceAction extends AttendanceHistoryEvent {
  final String action; // 'full_day', 'half_day', 'accept_all', 'reject'
  final String employeeId;
  final List<String> requestIds; // log_id values

  ProcessTeamAttendanceAction({
    required this.action,
    required this.employeeId,
    required this.requestIds,
  });
}

final class TeamAttendanceHistoryInitial extends AttendanceHistoryState {}

final class TeamAttendanceHistoryLoading extends AttendanceHistoryState {}

final class TeamAttendanceHistorySuccess extends AttendanceHistoryState {
  final List<Map<String, dynamic>> attendanceHistory;

  TeamAttendanceHistorySuccess({required this.attendanceHistory});
}

final class TeamAttendanceHistoryFailure extends AttendanceHistoryState {
  final String errorMessage;

  TeamAttendanceHistoryFailure({required this.errorMessage});
}

final class TeamPendingAttendanceRequestInitial
    extends AttendanceHistoryState {}

final class TeamPendingAttendanceRequestLoading
    extends AttendanceHistoryState {}

final class TeamPendingAttendanceRequestSuccess extends AttendanceHistoryState {
  final List<Map<String, dynamic>> attendanceHistory;

  TeamPendingAttendanceRequestSuccess({required this.attendanceHistory});
}

final class TeamPendingAttendanceRequestFailure extends AttendanceHistoryState {
  final String errorMessage;

  TeamPendingAttendanceRequestFailure({required this.errorMessage});
}

final class TeamPastAttendanceHistoryInitial extends AttendanceHistoryState {}

final class TeamPastAttendanceHistoryLoading extends AttendanceHistoryState {}

final class TeamPastAttendanceHistorySuccess extends AttendanceHistoryState {
  final List<Map<String, dynamic>> attendanceHistory;

  TeamPastAttendanceHistorySuccess({required this.attendanceHistory});
}

final class TeamPastAttendanceHistoryFailure extends AttendanceHistoryState {
  final String errorMessage;

  TeamPastAttendanceHistoryFailure({required this.errorMessage});
}

final class TeamPendingPastAttendanceRequestInitial
    extends AttendanceHistoryState {}

final class TeamPendingPastAttendanceRequestLoading
    extends AttendanceHistoryState {}

final class TeamPendingPastAttendanceRequestSuccess
    extends AttendanceHistoryState {
  final List<Map<String, dynamic>> attendanceHistory;

  TeamPendingPastAttendanceRequestSuccess({required this.attendanceHistory});
}

final class TeamPendingPastAttendanceRequestFailure
    extends AttendanceHistoryState {
  final String errorMessage;

  TeamPendingPastAttendanceRequestFailure({required this.errorMessage});
}
