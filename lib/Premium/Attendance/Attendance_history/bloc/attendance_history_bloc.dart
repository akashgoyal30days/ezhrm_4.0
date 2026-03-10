import 'package:flutter/cupertino.dart';

import '../../../../utils/logger.dart';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../Authentication/User_Information/user_session.dart';
import '../../../Configuration/ApiService.dart';
import '../../../Configuration/ApiUrlConfig.dart';
import '../../../SessionHandling/session_bloc.dart';

part 'attendance_history_event.dart';
part 'attendance_history_state.dart';

class AttendanceHistoryBloc
    extends Bloc<AttendanceHistoryEvent, AttendanceHistoryState> {
  final ApiService apiService;
  final UserSession userSession;
  final ApiUrlConfig apiUrlConfig;
  final SessionBloc sessionBloc;

  AttendanceHistoryBloc({
    required this.apiService,
    required this.userSession,
    required this.apiUrlConfig,
    required this.sessionBloc,
  }) : super(AttendanceHistoryInitial()) {
    on<FetchAttendanceHistory>(_onFetchAttendanceHistory);
  }

  String extractErrorMessage(Map<String, dynamic> response) {
    try {
      final message = response['message'];
      if (message != null && message is String && message.trim().isNotEmpty) {
        // Check if the message contains a JSON string (e.g., starts with '{')
        if (message.contains('{') && message.contains('}')) {
          // Extract the JSON part by removing the prefix (e.g., "Error: 400 - ")
          final jsonStartIndex = message.indexOf('{');
          final jsonString = message.substring(jsonStartIndex);
          // Parse the JSON string
          final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
          // Extract the inner 'message' field
          final innerMessage = jsonData['message'];
          if (innerMessage != null &&
              innerMessage is String &&
              innerMessage.trim().isNotEmpty) {
            return innerMessage.trim();
          }
        }
        // Fallback to the full message if no JSON or inner message found
        return message.toString().replaceAll('\n', ' ').trim();
      }
    } catch (e) {
      debugPrint('Error parsing error message: $e');
      print('Error parsing error message: $e');
    }
    return "An unexpected error occurs";
  }

  Future<void> _onFetchAttendanceHistory(FetchAttendanceHistory event,
      Emitter<AttendanceHistoryState> emit) async {
    emit(AttendanceHistoryLoading());

    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;

      if (uid == null || token == null) {
        sessionBloc.add(SessionExpired());
        emit(AttendanceHistoryFailure(
            errorMessage: 'Your session has expired. Please log in again.'));
        print('Invalid UID or Token: UID=$uid, Token=$token');
        return;
      }

      print('Fetching attendance history for UID: $uid with Token: $token');

      final Map<String, String> headers = {
        'Authorization':
        'Bearer $token', // Ensure Bearer token format if required
      };

      final endpoint = '${apiUrlConfig.showAttendanceHistoryPath}$uid';
      print('Endpoint: ${apiUrlConfig.baseUrl}$endpoint');

      final response = await apiService.makeRequest(
        endpoint: endpoint,
        method: 'GET',
        headers: headers,
      );

      print('API Response: $response');

      if (response['success'] == true) {
// Validate the structure of the response
        if (response['data'] == null || response['data']['data'] == null) {
          print('Invalid response structure: Missing data field');
          emit(AttendanceHistorySuccess(attendanceHistory: []));
          return;
        }

// Ensure data is a list
        if (response['data']['data'] is! List<dynamic>) {
          print(
              'Invalid data format: Expected a list, got ${response['data']['data'].runtimeType}');
          emit(AttendanceHistoryFailure(
              errorMessage:
              'Unable to load attendance data. Please try again later.'));
          return;
        }

        final attendanceHistory = response['data']['data'] as List<dynamic>;
        final attendanceHistoryData = attendanceHistory
            .map((item) {
          try {
            return Map<String, dynamic>.from(item);
          } catch (e) {
            debugPrint('Error parsing item: $item, Error: $e');
            print('Error parsing item: $item, Error: $e');
            return null;
          }
        })
            .where((item) => item != null)
            .cast<Map<String, dynamic>>()
            .toList();

        if (attendanceHistoryData.isNotEmpty) {
          emit(AttendanceHistorySuccess(
              attendanceHistory: attendanceHistoryData));
          print('Attendance History response: $attendanceHistoryData');
        } else {
          emit(AttendanceHistorySuccess(attendanceHistory: []));
          print(
              'No valid attendance history data returned, emitting success with empty list');
        }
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
        print('Error in fetching attendance history: $backendMessage');
        emit(AttendanceHistoryFailure(errorMessage: backendMessage));
      }
    } catch (e) {
      debugPrint('Exception in fetch attendance history: $e');
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(AttendanceHistoryFailure(errorMessage: errorMessage));
    }
  }
}

class TeamAttendanceHistoryBloc
    extends Bloc<AttendanceHistoryEvent, AttendanceHistoryState> {
  final ApiService apiService;
  final UserSession userSession;
  final ApiUrlConfig apiUrlConfig;
  final SessionBloc sessionBloc;

  TeamAttendanceHistoryBloc({
    required this.apiService,
    required this.userSession,
    required this.apiUrlConfig,
    required this.sessionBloc,
  }) : super(AttendanceHistoryInitial()) {
    on<FetchTeamAttendanceHistory>(_onFetchTeamAttendanceHistory);
    on<FetchTeamPendingAttendanceRequest>(_onFetchTeamPendingAttendanceRequest);

    on<FetchTeamPendingPastAttendanceRequest>(
        _onFetchTeamPendingPastAttendanceRequest);
    on<ProcessAttendanceRequest>(_onProcessAttendanceRequest);
    on<ProcessTeamAttendanceAction>(_onProcessTeamAttendanceAction);
  }

  String extractErrorMessage(Map<String, dynamic> response) {
    try {
      final message = response['message'];
      if (message != null && message is String && message.trim().isNotEmpty) {
        // Check if the message contains a JSON string (e.g., starts with '{')
        if (message.contains('{') && message.contains('}')) {
          // Extract the JSON part by removing the prefix (e.g., "Error: 400 - ")
          final jsonStartIndex = message.indexOf('{');
          final jsonString = message.substring(jsonStartIndex);
          // Parse the JSON string
          final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
          // Extract the inner 'message' field
          final innerMessage = jsonData['message'];
          if (innerMessage != null &&
              innerMessage is String &&
              innerMessage.trim().isNotEmpty) {
            return innerMessage.trim();
          }
        }
        // Fallback to the full message if no JSON or inner message found
        return message.toString().replaceAll('\n', ' ').trim();
      }
    } catch (e) {
      debugPrint('Error parsing error message: $e');
      print('Error parsing error message: $e');
    }
    return "An unexpected error occurs";
  }

  Future<void> _onFetchTeamAttendanceHistory(FetchTeamAttendanceHistory event,
      Emitter<AttendanceHistoryState> emit) async {
    emit(TeamAttendanceHistoryLoading());

    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;

      if (uid == null || token == null) {
        sessionBloc.add(SessionExpired());
        emit(TeamAttendanceHistoryFailure(
            errorMessage: 'Your session has expired. Please log in again.'));
        print('Invalid UID or Token: UID=$uid, Token=$token');
        return;
      }

      print(
          'Fetching team attendance history for UID: $uid with Token: $token');

      final Map<String, String> headers = {
        'Authorization':
        'Bearer $token', // Ensure Bearer token format if required
      };

      final endpoint =
          '${apiUrlConfig.getTeamAttendanceHistory}$uid?month=${event.month}&year=${event.year}';
      print('Endpoint: ${apiUrlConfig.baseUrl}$endpoint');

      final response = await apiService.makeRequest(
        endpoint: endpoint,
        method: 'GET',
        headers: headers,
      );

      print('Team attendance history API Response: $response');

      if (response['success'] == true) {
        if (response['data'] == null || response['data']['data'] == null) {
          print('Invalid response structure: Missing data field');
          emit(TeamAttendanceHistorySuccess(attendanceHistory: []));
          return;
        }

        if (response['data']['data'] is! List<dynamic>) {
          print(
              'Invalid data format: Expected a list, got ${response['data']['data'].runtimeType}');
          emit(TeamAttendanceHistoryFailure(
              errorMessage:
              'Unable to load attendance data. Please try again later.'));
          return;
        }

        final attendanceHistory = response['data']['data'] as List<dynamic>;
        final attendanceHistoryData = attendanceHistory
            .map((item) {
          try {
            return Map<String, dynamic>.from(item);
          } catch (e) {
            debugPrint('Error parsing item: $item, Error: $e');
            print('Error parsing item: $item, Error: $e');
            return null;
          }
        })
            .where((item) => item != null)
            .cast<Map<String, dynamic>>()
            .toList();

        if (attendanceHistoryData.isNotEmpty) {
          emit(TeamAttendanceHistorySuccess(
              attendanceHistory: attendanceHistoryData));
          print('Team Attendance History response: $attendanceHistoryData');
        } else {
          emit(TeamAttendanceHistorySuccess(attendanceHistory: []));
          print(
              'No valid team attendance history data returned, emitting success with empty list');
        }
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
        emit(TeamAttendanceHistoryFailure(errorMessage: backendMessage));
      }
    } catch (e) {
      debugPrint('Exception in fetch team attendance history: $e');
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(TeamAttendanceHistoryFailure(errorMessage: errorMessage));
    }
  }

  Future<void> _onFetchTeamPendingAttendanceRequest(
      FetchTeamPendingAttendanceRequest event,
      Emitter<AttendanceHistoryState> emit) async {
    emit(TeamPendingAttendanceRequestLoading());

    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;

      if (uid == null || token == null) {
        sessionBloc.add(SessionExpired());
        emit(TeamPendingAttendanceRequestFailure(
            errorMessage: 'Your session has expired. Please log in again.'));
        print('Invalid UID or Token: UID=$uid, Token=$token');
        return;
      }

      print(
          'Fetching team pending attendance request for UID: $uid with Token: $token');

      final Map<String, String> headers = {
        'Authorization':
        'Bearer $token', // Ensure Bearer token format if required
      };

      final endpoint =
          '${apiUrlConfig.getTeamPendingAttendanceRequest}?employee_id=$uid';
      print(
          'team pending attendance request complete url: ${apiUrlConfig.baseUrl}$endpoint');

      final response = await apiService.makeRequest(
        endpoint: endpoint,
        method: 'GET',
        headers: headers,
      );

      print('Team attendance request API Response: $response');

      if (response['success'] == true) {
        if (response['data'] == null || response['data']['data'] == null) {
          print('Invalid response structure: Missing data field');
          emit(TeamPendingAttendanceRequestSuccess(attendanceHistory: []));
          return;
        }

        if (response['data']['data'] is! List<dynamic>) {
          print(
              'Invalid data format: Expected a list, got ${response['data']['data'].runtimeType}');
          emit(TeamPendingAttendanceRequestFailure(
              errorMessage:
              'Unable to load attendance data. Please try again later.'));
          return;
        }

        final attendanceHistory = response['data']['data'] as List<dynamic>;
        final attendanceHistoryData = attendanceHistory
            .map((item) {
          try {
            return Map<String, dynamic>.from(item);
          } catch (e) {
            debugPrint('Error parsing item: $item, Error: $e');
            print('Error parsing item: $item, Error: $e');
            return null;
          }
        })
            .where((item) => item != null)
            .cast<Map<String, dynamic>>()
            .toList();

        if (attendanceHistoryData.isNotEmpty) {
          emit(TeamPendingAttendanceRequestSuccess(
              attendanceHistory: attendanceHistoryData));
          print('Team Attendance request response: $attendanceHistoryData');
        } else {
          emit(TeamPendingAttendanceRequestSuccess(attendanceHistory: []));
          print(
              'No valid team attendance request data returned, emitting success with empty list');
        }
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
        print('Error in fetching team attendance request: $backendMessage');
        emit(TeamPendingAttendanceRequestFailure(errorMessage: backendMessage));
      }
    } catch (e) {
      debugPrint('Exception in fetch team pending attendance request: $e');
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(TeamPendingAttendanceRequestFailure(errorMessage: errorMessage));
    }
  }

  Future<void> _onFetchTeamPendingPastAttendanceRequest(
      FetchTeamPendingPastAttendanceRequest event,
      Emitter<AttendanceHistoryState> emit) async {
    emit(TeamPendingPastAttendanceRequestLoading());

    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;

      if (uid == null || token == null) {
        sessionBloc.add(SessionExpired());
        emit(TeamPendingPastAttendanceRequestFailure(
            errorMessage: 'Your session has expired. Please log in again.'));
        print('Invalid UID or Token: UID=$uid, Token=$token');
        return;
      }

      print(
          'Fetching team past attendance request for UID: $uid with Token: $token');

      final Map<String, String> headers = {
        'Authorization':
        'Bearer $token', // Ensure Bearer token format if required
      };

      final endpoint =
          '${apiUrlConfig.getTeamPastPendingAttendanceRequest}?employee_id=$uid';
      print('Endpoint: ${apiUrlConfig.baseUrl}$endpoint');

      final response = await apiService.makeRequest(
        endpoint: endpoint,
        method: 'GET',
        headers: headers,
      );

      print('Fetching team past attendance request API Response: $response');

      if (response['success'] == true) {
// Validate the structure of the response
        if (response['data'] == null || response['data']['data'] == null) {
          print(
              'Invalid response team past attendance request structure: Missing data field');
          emit(TeamPendingPastAttendanceRequestSuccess(attendanceHistory: []));
          return;
        }

// Ensure data is a list
        if (response['data']['data'] is! List<dynamic>) {
          print(
              'Invalid data format: Expected a list, got ${response['data']['data'].runtimeType}');
          emit(TeamPendingPastAttendanceRequestFailure(
              errorMessage:
              'Unable to load attendance data. Please try again later.'));
          return;
        }

        final attendanceHistory = response['data']['data'] as List<dynamic>;
        final attendanceHistoryData = attendanceHistory
            .map((item) {
          try {
            return Map<String, dynamic>.from(item);
          } catch (e) {
            debugPrint('Error parsing item: $item, Error: $e');
            print('Error parsing item: $item, Error: $e');
            return null;
          }
        })
            .where((item) => item != null)
            .cast<Map<String, dynamic>>()
            .toList();

        if (attendanceHistoryData.isNotEmpty) {
          emit(TeamPendingPastAttendanceRequestSuccess(
              attendanceHistory: attendanceHistoryData));
          print(
              'Team Past Attendance request response: $attendanceHistoryData');
        } else {
          emit(TeamPendingPastAttendanceRequestSuccess(attendanceHistory: []));
          print(
              'No valid team past attendance request data returned, emitting success with empty list');
        }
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
        print(
            'Error in fetching team past attendance request: $backendMessage');
        emit(TeamPendingPastAttendanceRequestFailure(
            errorMessage: backendMessage));
      }
    } catch (e) {
      debugPrint('Exception in fetch team pending past attendance request: $e');
      String errorMessage = "An unexpected error occurs";

      if (e.toString().contains("SocketException") ||
          e.toString().contains("Failed host lookup")) {
        errorMessage = "Please check your internet connection.";
      } else if (e.toString().contains("TimeoutException")) {
        errorMessage = "The server took too long to respond. Try again later.";
      }
      emit(TeamPendingPastAttendanceRequestFailure(errorMessage: errorMessage));
    }
  }

  Future<void> _onProcessAttendanceRequest(ProcessAttendanceRequest event,
      Emitter<AttendanceHistoryState> emit) async {
    emit(ProcessAttendanceRequestLoading());

    try {
      final String? token = await userSession.token;

      if (token == null) {
        sessionBloc.add(SessionExpired());
        emit(ProcessAttendanceRequestFailure(
            errorMessage: 'Your session has expired. Please log in again.'));
        return;
      }

      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      final Map<String, dynamic> body = {
        'employee_id': event.employeeId,
        'status': event.status,
      };

      final response = await apiService.makeRequest(
        endpoint: '${apiUrlConfig.processPastAttendanceRequest}${event.attendanceId}',
        method: 'PUT',
        headers: headers,
        body: body,
      );

      print('Process Attendance Request API Response: $response');

      if (response['success'] == true) {
        emit(ProcessAttendanceRequestSuccess(
            message: response['message'] ?? 'Status updated successfully.'));
      } else {
        final String backendMessage = extractErrorMessage(response);
        if (backendMessage.toLowerCase().contains('invalid token') ||
            backendMessage.toLowerCase().contains('session expired')) {
          sessionBloc.add(SessionExpired());
        }
        emit(ProcessAttendanceRequestFailure(errorMessage: backendMessage));
      }
    } catch (e) {
      debugPrint('Exception in process attendance request: $e');
      String errorMessage = "An unexpected error occurred";
      if (e.toString().contains("SocketException")) {
        errorMessage = "Please check your internet connection.";
      }
      emit(ProcessAttendanceRequestFailure(errorMessage: errorMessage));
    }
  }

  Future<void> _onProcessTeamAttendanceAction(ProcessTeamAttendanceAction event,
      Emitter<AttendanceHistoryState> emit) async {
    emit(ProcessAttendanceRequestLoading());

    try {
      final String? token = await userSession.token;

      if (token == null) {
        sessionBloc.add(SessionExpired());
        emit(ProcessAttendanceRequestFailure(
            errorMessage: 'Your session has expired. Please log in again.'));
        return;
      }

      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      final Map<String, dynamic> body = {
        'action': event.action,
        'employee_id': event.employeeId,
        'request_ids': event.requestIds,
      };

      debugPrint('Process Team Attendance request API url is : ${apiUrlConfig.processAttendanceRequest}');
      debugPrint('Process Team Attendance request body is : $body');

      final response = await apiService.makeRequest(
        endpoint: apiUrlConfig.processAttendanceRequest,
        method: 'POST',
        headers: headers,
        body: body,
      );

      print('Process Team Attendance Action API Response: $response');

      if (response['success'] == true) {
        emit(ProcessAttendanceRequestSuccess(
            message: response['message'] ?? 'Action processed successfully.'));
      } else {
        final String backendMessage = extractErrorMessage(response);
        if (backendMessage.toLowerCase().contains('invalid token') ||
            backendMessage.toLowerCase().contains('session expired')) {
          sessionBloc.add(SessionExpired());
        }
        emit(ProcessAttendanceRequestFailure(errorMessage: backendMessage));
      }
    } catch (e) {
      debugPrint('Exception in process team attendance action: $e');
      String errorMessage = "An unexpected error occurred";
      if (e.toString().contains("SocketException")) {
        errorMessage = "Please check your internet connection.";
      }
      emit(ProcessAttendanceRequestFailure(errorMessage: errorMessage));
    }
  }
}