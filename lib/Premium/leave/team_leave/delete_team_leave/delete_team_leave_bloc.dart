import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';

import '../../../Attendance/Get_Today_Attendance/bloc/get_today_attendance_bloc.dart';
import '../../../Authentication/User_Information/user_session.dart';
import '../../../Configuration/ApiService.dart';
import '../../../Configuration/ApiUrlConfig.dart';
import '../../../SessionHandling/session_bloc.dart';
import '../get_team_leave/bloc/get_team_leave_bloc.dart';

part 'delete_team_leave_event.dart';
part 'delete_team_leave_state.dart';

class DeleteTeamLeaveBloc extends Bloc<DeleteTeamLeaveEvent, DeleteTeamLeaveState> {
  final ApiService apiService; // Dependency
  final UserSession userSession; // Dependency
  final ApiUrlConfig apiUrlConfig;
  final SessionBloc sessionBloc;
  final GetTeamLeaveBloc getTeamLeaveBloc;

  DeleteTeamLeaveBloc({
    required this.apiService,
    required this.userSession,
    required this.apiUrlConfig,
    required this.sessionBloc,
    required this.getTeamLeaveBloc
  }) : super(DeleteTeamLeaveInitial()) {
    on<DeleteTeamLeave>(_onDeleteTeamLeave);
  }

  Future<void> _onDeleteTeamLeave(DeleteTeamLeave event, Emitter<DeleteTeamLeaveState> emit) async {
    debugPrint(
        '🔄 DeleteTeamLeave event triggered for leaveApplicationId: ${event.leaveId}');
    emit(DeleteTeamLeaveLoading());

    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;

      debugPrint('🆔 UID from session: $uid');
      debugPrint('🔐 Token from session: $token');

      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      final Map<String, dynamic> body = {
        "approved_at" : event.approvedAt,
        "approved_by": "$uid",
        "status": "Cancelled",
      };

      debugPrint(
          '📡 Sending DELETE (PUT) request to endpoint: ${apiUrlConfig.deleteEmployeeLeave}${event.leaveId}');
      debugPrint('📝 Request Headers: $headers');
      debugPrint('📝 Request Body: $body');

      final deleteResponse = await apiService.makeRequest(
        endpoint:
        '${apiUrlConfig.rejectTeamLeave}${event.leaveId}',
        method: 'PUT',
        headers: headers,
        body: body,
      );

      debugPrint('📥 Delete Team Leave Response: $deleteResponse');

      if (deleteResponse['success'] == true) {
        debugPrint('✅Team Leave deletion successful');
        final message = deleteResponse['data']['message'];
        emit(DeleteTeamLeaveSuccess(message: message));
        getTeamLeaveBloc.add(GetTeamLeave());
      } else {
        final errorMessage = extractErrorMessage(deleteResponse);
        debugPrint('❌ Delete team leave failed with message: $errorMessage');
        emit(DeleteTeamLeaveFailure(errorMessage : errorMessage));
      }
    } catch (e) {
      debugPrint('🔥 Exception occurred during delete team leave process: $e');
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(DeleteTeamLeaveFailure(errorMessage : errorMessage));
    }
  }

}

