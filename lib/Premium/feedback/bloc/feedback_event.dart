part of 'feedback_bloc.dart';

@immutable
sealed class FeedbackEvent {}

// ignore: must_be_immutable
class FeedbackActivity extends FeedbackEvent {
  // ignore: non_constant_identifier_names
  String? employee_id;
  final String feedback_text;
  // final File file_url;
  // ignore: non_constant_identifier_names

  FeedbackActivity({
    required this.feedback_text,
    // required this.file_url,
  });
}
