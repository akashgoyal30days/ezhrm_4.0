part of 'apply_lwp_bloc.dart';

@immutable
sealed class ApplyLWPState {}

final class ApplyLWPInitial extends ApplyLWPState {}

final class ApplyLWPLoading extends ApplyLWPState {}

final class ApplyLWPSuccess extends ApplyLWPState {
  final List<Map<String, dynamic>> employeeApplyLWP;

  ApplyLWPSuccess({required this.employeeApplyLWP});
}

final class ApplyLWPFailure extends ApplyLWPState {
  final String errorMessage;

  ApplyLWPFailure({required this.errorMessage});
}
