part of 'reimbursement_bloc.dart';

@immutable
sealed class ReimbursementEvent {}

// ignore: must_be_immutable
class AddReimbursement extends ReimbursementEvent {
  int? employee_id;
  final String date;
  // ignore: non_constant_identifier_names
  final String amount;
  // ignore: non_constant_identifier_names
  final String expense_against_id;
  final String description;
  final String expense_client_id;
  File? document;

  // ignore: non_constant_identifier_names
  AddReimbursement(
      // ignore: non_constant_identifier_names
      {required this.date,
      required this.amount,
      required this.expense_against_id,
      required this.description,
      required this.expense_client_id,
      required this.document});
}

class GetReimbursment extends ReimbursementEvent {}
