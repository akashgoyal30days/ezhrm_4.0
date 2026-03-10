import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';

import '../../../Authentication/User_Information/user_session.dart';
import '../../../Configuration/ApiService.dart';
import '../../../Configuration/ApiUrlConfig.dart';
import '../../../SessionHandling/session_bloc.dart';
import '../../Employee_Leave_quota/bloc/leave_quota_bloc.dart';
import '../../Leave_status/bloc/leave_status_bloc.dart';

part 'apply_lwp_event.dart';
part 'apply_lwp_state.dart';

class ApplyLWPBloc extends Bloc<ApplyLWPEvent, ApplyLWPState> {
  final ApiService apiService;
  final UserSession userSession;
  final ApiUrlConfig apiUrlConfig;
  final LeaveQuotaBloc leaveQuotaBloc;
  final LeaveStatusBloc leaveStatusBloc;
  final SessionBloc sessionBloc;

  ApplyLWPBloc({
    required this.apiService,
    required this.userSession,
    required this.apiUrlConfig,
    required this.leaveQuotaBloc,
    required this.leaveStatusBloc,
    required this.sessionBloc,
  }) : super(ApplyLWPInitial()) {
    on<ApplyLWP>(_onApplyLWP);
  }

  Future<void> _onApplyLWP(ApplyLWP event, Emitter<ApplyLWPState> emit) async {
    emit(ApplyLWPLoading());

    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;

      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': ' $token',
      };

      final body = {
        'employee_id': event.employee_id ?? uid,
        'credit_type': event.credit_type,
        'start_date': event.start_date,
        'end_date': event.end_date,
        'total_days': event.total_days,
        'reason': event.reason,
      };

      final response = await apiService.makeRequest(
        endpoint: apiUrlConfig.applyLwp,
        method: 'POST',
        headers: headers,
        body: body,
      );

      debugPrint('Apply Lwp response is $response');
      if (response['success'] == true) {
        final applyLWPResponse =
        response['data']['data'] as Map<String, dynamic>?;
        if (applyLWPResponse != null) {
          emit(ApplyLWPSuccess(employeeApplyLWP: [applyLWPResponse]));
          leaveQuotaBloc.add(FetchEmployeeLeaveQuota());
          leaveStatusBloc.add(FetchLeaveStatus());
        } else {
          emit(ApplyLWPFailure(errorMessage: 'No data found'));
        }
      } else {
        final String errorMessage = extractErrorMessage(response);
        if (errorMessage.toLowerCase().contains('invalid token') ||
            errorMessage.toLowerCase().contains('session expired')) {
          sessionBloc.add(SessionExpired());
        } else if (errorMessage.contains('User not found')) {
          sessionBloc.add(UserNotFound());
        } else {
          emit(ApplyLWPFailure(errorMessage: errorMessage));
        }
      }
    } catch (e) {
      String errorMessage = "An unexpected error occurs";
      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(ApplyLWPFailure(errorMessage: errorMessage));
    }
  }

  String extractErrorMessage(Map<String, dynamic> response) {
    if (response['message'] != null) {
      return response['message'].toString();
    }
    if (response['error'] != null) {
      return response['error'].toString();
    }
    return 'An unknown error occurred';
  }
}
