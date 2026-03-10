import '../../../../utils/logger.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';

import '../../../Attendance/Get_Today_Attendance/bloc/get_today_attendance_bloc.dart';
import '../../../Authentication/User_Information/user_session.dart';
import '../../../Configuration/ApiService.dart';
import '../../../Configuration/ApiUrlConfig.dart';
import '../../../SessionHandling/session_bloc.dart';
import '../modal/leave_card_model.dart';
import '../modal/leave_modal.dart';

part 'leave_status_event.dart';
part 'leave_status_state.dart';

class LeaveStatusBloc extends Bloc<LeaveStatusEvent, LeaveStatusState> {
  final ApiService apiService; // Dependency
  final UserSession userSession; // Dependency
  final ApiUrlConfig apiUrlConfig;
  final SessionBloc sessionBloc;

  LeaveStatusBloc(
      {required this.apiService,
      required this.userSession,
      required this.apiUrlConfig,
      required this.sessionBloc})
      : super(LeaveStatusInitial()) {
    on<FetchLeaveStatus>(_onFetchLeaveStatus);
  }

  Future<void> _onFetchLeaveStatus(
      FetchLeaveStatus event, Emitter<LeaveStatusState> emit) async {
    printLog('🔄 FetchLeaveStatus event triggered');
    emit(LeaveStatusLoading());

    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;
      printLog('🆔 UID: $uid');
      printLog('🔐 Token: $token');

      final headers = {'Authorization': 'Bearer $token'};
      Map<int, String> quotaMap = {};

      // 1. Fetch Leave Quotas
      printLog('📡 Fetching Leave Quotas...');
      final quotaResponse = await apiService.makeRequest(
        endpoint: '${apiUrlConfig.getEmployeeLeaveQuotaPath}$uid',
        method: 'GET',
        headers: headers,
      );
      printLog('📥 Quota Response: $quotaResponse');

      if (quotaResponse['success'] == true) {
        final quotaList = (quotaResponse['data']['data'] as List)
            .map((json) => LeaveQuota.fromJson(json))
            .toList();
        printLog('✅ Parsed Quota List: $quotaList');

        quotaMap = {
          for (var quota in quotaList) quota.quotaid: quota.leaveTypeName
        };
        printLog('📌 Quota Map: $quotaMap');
      }
      if (quotaResponse['message'] ==
          "No leave quota found for this employee.") {
        emit(LeaveStatusFailure(
            errorMessage: 'Failed to fetch employee leave status info'));
      }

      // 3. Fetch Leave Applications
      printLog('📡 Fetching Leave Applications...');
      final response = await apiService.makeRequest(
        endpoint: '${apiUrlConfig.showEmployeeLeaveStatusPath}$uid',
        method: 'GET',
        headers: headers,
      );
      printLog('📥 Leave Applications Response: $response');

      if (response['success'] == true) {
        final leaveStatusData = response['data']['data'] as List;

        final leaveCards = leaveStatusData.map((leaveJson) {
          final leave = Map<String, dynamic>.from(leaveJson);
          final quotaId = LeaveQuota.parseQuotaId(leave['quota_id']);
          final matchedName = quotaMap[quotaId] ?? 'Unknown Leave';

          return LeaveCardModel.fromJson({
            ...leave,
            'leave_type_name': matchedName,
          });
        }).toList();

        printLog('📄 Leave Cards Created: $leaveCards');
        emit(LeaveStatusSuccess(leaveCards));
        printLog('✅ Employee leave status fetched successfully.');
      } else {
        final String errorMessage = extractErrorMessage(response);
        printLog('⚠️ Error Message: $errorMessage');

        if (errorMessage.toLowerCase().contains('invalid token') ||
            errorMessage.toLowerCase().contains('session expired')) {
          printLog('🚫 Session expired - triggering SessionExpired event');
          sessionBloc.add(SessionExpired());
        } else if (errorMessage.contains('User not found')) {
          printLog('❌ User not found - triggering UserNotFound event');
          sessionBloc.add(UserNotFound());
        } else if (errorMessage.contains('No leave applications found.')) {
          final String settingValue = response['setting']?.toString() ?? '0';
          printLog('📭 No leave applications found, setting = $settingValue');
          emit(LeaveStatusSuccess([]));
        } else {
          emit(LeaveStatusFailure(errorMessage: errorMessage));
          printLog("❗ General Error: $errorMessage");
        }
      }
    } catch (e) {
      printLog('🔥 Exception Caught: $e');
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(LeaveStatusFailure(errorMessage: errorMessage));
    }
  }
}

class DeleteBloc extends Bloc<DeleteEvent, DeleteState> {
  final ApiService apiService; // Dependency
  final UserSession userSession; // Dependency
  final ApiUrlConfig apiUrlConfig;
  final SessionBloc sessionBloc;
  final LeaveStatusBloc leaveStatusBloc;

  DeleteBloc(
      {required this.apiService,
      required this.userSession,
      required this.apiUrlConfig,
      required this.sessionBloc,
      required this.leaveStatusBloc})
      : super(DeleteInitial()) {
    on<DeleteItem>(_deleteItem);
  }

  Future<void> _deleteItem(DeleteItem event, Emitter<DeleteState> emit) async {
    printLog(
        '🔄 DeleteItem event triggered for leaveApplicationId: ${event.leaveApplicationId}');
    emit(DeleteLoading());

    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;

      printLog('🆔 UID from session: $uid');
      printLog('🔐 Token from session: $token');

      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      final Map<String, dynamic> body = {
        "approved_by": "$uid",
        "status": "Cancelled",
      };

      printLog(
          '📡 Sending DELETE (PUT) request to endpoint: ${apiUrlConfig.deleteEmployeeLeave}${event.leaveApplicationId}');
      printLog('📝 Request Headers: $headers');
      printLog('📝 Request Body: $body');

      final deleteResponse = await apiService.makeRequest(
        endpoint:
            '${apiUrlConfig.deleteEmployeeLeave}${event.leaveApplicationId}',
        method: 'PUT',
        headers: headers,
        body: body,
      );

      printLog('📥 Delete Response: $deleteResponse');

      if (deleteResponse['success'] == true) {
        printLog('✅ Leave deletion successful');
        emit(DeleteSuccess());
        leaveStatusBloc.add(FetchLeaveStatus());
      } else {
        final errorMessage = extractErrorMessage(deleteResponse);
        printLog('❌ Delete failed with message: $errorMessage');
        emit(DeleteFailure(errorMessage));
      }
    } catch (e) {
      printLog('🔥 Exception during delete process: $e');
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(DeleteFailure(errorMessage));
    }
  }
}
