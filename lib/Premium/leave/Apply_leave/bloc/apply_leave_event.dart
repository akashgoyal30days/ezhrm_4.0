part of 'apply_leave_bloc.dart';

@immutable
sealed class ApplyLeaveEvent {}

class ApplyLeave extends ApplyLeaveEvent {
  // ignore: non_constant_identifier_names
  final int? employee_id;
  // ignore: non_constant_identifier_names
  final int quota_id;
  // ignore: non_constant_identifier_names
  final String credit_type;
  final String start_date;
  final String end_date;
  // ignore: non_constant_identifier_names
  final double total_days;
  final String reason;
  final String? status;
  // ignore: non_constant_identifier_names
  final int? approved_by;
  // ignore: non_constant_identifier_names
  final String? remarks;
  // ignore: non_constant_identifier_names

  ApplyLeave({
    this.employee_id,
    // ignore: non_constant_identifier_names
    required this.quota_id,
    required this.credit_type,
    required this.start_date,
    required this.end_date,
    required this.total_days,
    required this.reason,
    this.status,
    this.approved_by,
    this.remarks,
  });
}

class LeaveSetting extends ApplyLeaveEvent {}
