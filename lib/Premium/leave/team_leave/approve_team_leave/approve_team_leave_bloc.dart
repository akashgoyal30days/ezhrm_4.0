import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../Attendance/Get_Today_Attendance/bloc/get_today_attendance_bloc.dart';
import '../../../Authentication/User_Information/user_session.dart';
import '../../../Configuration/ApiService.dart';
import '../../../Configuration/ApiUrlConfig.dart';
import '../../../SessionHandling/session_bloc.dart';

part 'approve_team_leave_event.dart';
part 'approve_team_leave_state.dart';

class ApproveTeamLeaveBloc extends Bloc<ApproveTeamLeaveEvent, ApproveTeamLeaveState> {
  final ApiService apiService;
  final UserSession userSession;
  final ApiUrlConfig apiUrlConfig;
  final SessionBloc sessionBloc;

  ApproveTeamLeaveBloc({
    required this.apiService,
    required this.userSession,
    required this.apiUrlConfig,
    required this.sessionBloc,
  }) : super(ApproveTeamLeaveInitial()) {
    on<ApproveTeamLeave>(_onApproveTeamLeave);
  }

  Future<void> _onApproveTeamLeave(ApproveTeamLeave event, Emitter<ApproveTeamLeaveState> emit) async {
    emit(ApproveTeamLeaveLoading() );

    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;

      if (uid == null || token == null) {
        sessionBloc.add(SessionExpired());
        emit(ApproveTeamLeaveFailure(
            errorMessage: 'Your session has expired. Please log in again.'));
        print('Invalid UID or Token: UID=$uid, Token=$token');
        return;
      }

      print('Approving leave for leave id: ${event.leaveId} with Token: $token');

      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', // Ensure Bearer token format if required
      };

      final endpoint = '${apiUrlConfig.approveTeamLeave}${event.leaveId}';
      print('Full url for approve team leave: ${apiUrlConfig.baseUrl}$endpoint');

      final body = {
        'status': 'Approved',
        'approved_at': event.approvedAt,
        'approved_by': uid,
      };
      print('body for approve team leave is $body');
      final response = await apiService.makeRequest(
          endpoint: endpoint,
          method: 'PUT',
          headers: headers,
          body: body
      );

      print('Approve team leave API Response: $response');

      if (response['success'] == true) {

        if (response['data'] == null) {
          print('Invalid response structure: Missing data field');
          emit(ApproveTeamLeaveFailure(errorMessage: 'No response got from server'));
          return;
        }

        final applyTeamLeave = response['data'];

        emit(ApproveTeamLeaveSuccess(message: applyTeamLeave['message']));
        print('Approve team leave response: ${applyTeamLeave['message']}');
      } else {
        final String backendMessage = extractErrorMessage(response);
        if (backendMessage.toLowerCase().contains('invalid token') ||
            backendMessage.toLowerCase().contains('session expired')) {
          sessionBloc.add(SessionExpired());
          print('Session is expired: $backendMessage');
        } else if (backendMessage.toLowerCase().contains('user not found')) {
          sessionBloc.add(UserNotFound());
          print('User not found: $backendMessage');
        }
        print('Error in fetching team attendance history: $backendMessage');
        emit(ApproveTeamLeaveFailure(errorMessage: backendMessage));
      }
    } catch (e) {
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(ApproveTeamLeaveFailure(errorMessage: errorMessage));
    }
  }

}
