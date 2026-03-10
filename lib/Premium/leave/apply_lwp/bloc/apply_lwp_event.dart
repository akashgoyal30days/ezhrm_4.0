part of 'apply_lwp_bloc.dart';

@immutable
sealed class ApplyLWPEvent {}

class ApplyLWP extends ApplyLWPEvent {
  final int? employee_id;
  final int? quota_id;
  final String credit_type;
  final String start_date;
  final String end_date;
  final double total_days;
  final String reason;

  ApplyLWP({
    this.employee_id,
    this.quota_id,
    required this.credit_type,
    required this.start_date,
    required this.end_date,
    required this.total_days,
    required this.reason,
  });
}
