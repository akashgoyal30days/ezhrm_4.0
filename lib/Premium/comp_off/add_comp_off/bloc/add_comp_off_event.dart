part of 'add_comp_off_bloc.dart';

@immutable
sealed class AddCompOffEvent {}

class AddCompOff extends AddCompOffEvent {
  // int? employee_id;
  // ignore: non_constant_identifier_names
  final String earned_type;
  final String earned_date;
  final String reason;

  // ignore: non_constant_identifier_names
  AddCompOff({
    required this.earned_type,
    required this.earned_date,
    required this.reason,
  });
}
