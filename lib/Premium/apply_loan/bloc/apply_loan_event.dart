part of 'apply_loan_bloc.dart';

@immutable
sealed class ApplyLoanEvent {}

class GetApplyLoan extends ApplyLoanEvent {}

class ApplyLoan extends ApplyLoanEvent {
  // ignore: non_constant_identifier_names
  final double loan_amount;
  final double emi_amount;
  // ignore: non_constant_identifier_names
  // ignore: non_constant_identifier_names

  ApplyLoan({required this.loan_amount, required this.emi_amount});
}
