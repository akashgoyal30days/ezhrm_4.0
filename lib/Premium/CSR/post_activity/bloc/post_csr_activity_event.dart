part of 'post_csr_activity_bloc.dart';

@immutable
sealed class PostCsrActivityEvent {}

// ignore: must_be_immutable
class PostCsrActivity extends PostCsrActivityEvent {
  String? employee_id;
  final String description;
  final File activity;

  PostCsrActivity({
    required this.activity,
    required this.description,
  });
}
