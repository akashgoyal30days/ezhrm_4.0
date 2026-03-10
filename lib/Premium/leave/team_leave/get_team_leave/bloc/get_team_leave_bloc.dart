import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../../Attendance/Get_Today_Attendance/bloc/get_today_attendance_bloc.dart';
import '../../../../Authentication/User_Information/user_session.dart';
import '../../../../Configuration/ApiService.dart';
import '../../../../Configuration/ApiUrlConfig.dart';
import '../../../../SessionHandling/session_bloc.dart';

part 'get_team_leave_event.dart';
part 'get_team_leave_state.dart';

class GetTeamLeaveBloc extends Bloc<GetTeamLeaveEvent, GetTeamLeaveState> {
  final ApiService apiService; // Dependency
  final UserSession userSession; // Dependency
  final ApiUrlConfig apiUrlConfig;
  final SessionBloc sessionBloc;

  GetTeamLeaveBloc({
    required this.apiService,
    required this.userSession,
    required this.apiUrlConfig,
    required this.sessionBloc
  }) : super(GetTeamLeaveInitial()) {
    on<GetTeamLeave>(_onGetTeamLeave);
  }

  Future<void> _onGetTeamLeave(GetTeamLeave event, Emitter<GetTeamLeaveState> emit) async {
    emit(GetTeamLeaveLoading()); // Emit loading state

    try {
      // Fetch UID and Token from UserSession
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;

      print('Getting team leave for UID: $uid with Token: $token');

      // Prepare headers with Authorization
      final Map<String, String> headers = {
        'Authorization': token ?? '', // Add 'Bearer ' if your API requires it
      };

      // Call the API to fetch company info
      final response = await apiService.makeRequest(
          endpoint: '${apiUrlConfig.getTeamLeave}?employee_id=$uid',
          method: 'GET',
          headers: headers);
      print('Team leave API endpoint is ${apiUrlConfig.getTeamLeave}$uid');
      print('Team leave API Response: $response');

      // Check response
      if (response['success'] == true) {
        // Safely extract the data
        final teamLeaveResponse = response['data']['data'] as List<dynamic>;

        final teamLeaveData = teamLeaveResponse
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        emit(GetTeamLeaveSuccess(leaveRequests: teamLeaveData));
        print(
            'team leave retrieved successfully: $teamLeaveData');
      } else {
        final String errorMessage = extractErrorMessage(response);
        if (errorMessage.toLowerCase().contains('invalid token') ||
            errorMessage.toLowerCase().contains('session expired')) {
          sessionBloc.add(SessionExpired());
          print('Session is expired: $errorMessage');
        } else if (errorMessage.contains('User not found')) {
          sessionBloc.add(UserNotFound());
          print('User not found: $errorMessage');
        } else {
          print('Failed to get team leave: $errorMessage');
          emit(GetTeamLeaveFailure(errorMessage: errorMessage));
        }
      }
    } catch (e) {
      print('exception caught in fetching team leave: $e');
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(GetTeamLeaveFailure(errorMessage: errorMessage));
    }
  }
}
