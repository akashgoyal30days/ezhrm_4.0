import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';

import '../../../Attendance/Get_Today_Attendance/bloc/get_today_attendance_bloc.dart';
import '../../../Authentication/User_Information/user_session.dart';
import '../../../Configuration/ApiService.dart';
import '../../../Configuration/ApiUrlConfig.dart';
import '../../../SessionHandling/session_bloc.dart';
import '../get_team_leave/bloc/get_team_leave_bloc.dart';


part 'forward_team_leave_event.dart';
part 'forward_team_leave_state.dart';

class ForwardTeamLeaveBloc extends Bloc<ForwardTeamLeaveEvent, ForwardTeamLeaveState> {
  final ApiService apiService; // Dependency
  final UserSession userSession; // Dependency
  final ApiUrlConfig apiUrlConfig;
  final SessionBloc sessionBloc;
  final GetTeamLeaveBloc getTeamLeaveBloc;

  ForwardTeamLeaveBloc({
    required this.apiService,
    required this.userSession,
    required this.apiUrlConfig,
    required this.sessionBloc,
    required this.getTeamLeaveBloc
  }) : super(ForwardTeamLeaveInitial()) {
    on<ForwardTeamLeave>(_onForwardTeamLeave);
  }

  Future<void> _onForwardTeamLeave(ForwardTeamLeave event, Emitter<ForwardTeamLeaveState> emit) async {
    debugPrint(
        '🔄 Forward team event triggered for leaveApplicationId: ${event.leaveId}');
    emit(ForwardTeamLeaveLoading());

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
        "employee_id": "$uid",
      };

      debugPrint(
          '📡 Sending Forward team lead request to endpoint: ${apiUrlConfig.forwardTeamLeave}${event.leaveId}');
      debugPrint('📝 Request Headers: $headers');
      debugPrint('📝 Request Body: $body');

      final deleteResponse = await apiService.makeRequest(
        endpoint:
        '${apiUrlConfig.forwardTeamLeave}${event.leaveId}',
        method: 'POST',
        headers: headers,
        body: body,
      );

      debugPrint('📥 Forward Team Leave Response: $deleteResponse');

      if (deleteResponse['success'] == true) {
        debugPrint('✅Forward team Leave successfully');
        final message = deleteResponse['data']['message'];
        emit(ForwardTeamLeaveSuccess(message: message));
        getTeamLeaveBloc.add(GetTeamLeave());
      } else {
        final errorMessage = extractErrorMessage(deleteResponse);
        debugPrint('❌ Forward team leave failed with message: $errorMessage');
        emit(ForwardTeamLeaveFailure(errorMessage : errorMessage));
      }
    } catch (e) {
      debugPrint('🔥 Exception occurred during forward team leave process: $e');
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(ForwardTeamLeaveFailure(errorMessage : errorMessage));
    }
  }
}

