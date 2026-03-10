part of 'work_from_home_bloc.dart';

@immutable
sealed class WorkFromHomeEvent {}

// ignore: must_be_immutable
class RequestWorkFromHome extends WorkFromHomeEvent {
  // ignore: non_constant_identifier_names
  double? employee_id;
  final String start_date;
  final String end_date;
  final String reason;
  // ignore: non_constant_identifier_names
  // ignore: non_constant_identifier_names

  RequestWorkFromHome(
      {required this.start_date, required this.end_date, required this.reason});
}

class GetWorkFromHome extends WorkFromHomeEvent {}
