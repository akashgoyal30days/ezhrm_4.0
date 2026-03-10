import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';

import '../../../Authentication/User_Information/user_session.dart';
import '../../../Configuration/ApiService.dart';
import '../../../Configuration/ApiUrlConfig.dart';
import '../../../SessionHandling/session_bloc.dart';

part 'team_reimbursement_event.dart';
part 'team_reimbursement_state.dart';

class TeamReimbursementBloc
    extends Bloc<TeamReimbursementEvent, TeamReimbursementState> {
  final ApiService apiService;
  final UserSession userSession;
  final ApiUrlConfig apiUrlConfig;
  final SessionBloc sessionBloc;

  TeamReimbursementBloc({
    required this.apiService,
    required this.userSession,
    required this.apiUrlConfig,
    required this.sessionBloc,
  }) : super(TeamReimbursementInitial()) {
    on<FetchTeamReimbursement>(_onFetchTeamReimbursement);
    on<ApproveTeamReimbursement>(_onApproveTeamReimbursement);
    on<RejectTeamReimbursement>(_onRejectTeamReimbursement);
    on<ForwardTeamReimbursement>(_onForwardTeamReimbursement);
  }

  String extractErrorMessage(Map<String, dynamic> response) {
    try {
      final message = response['message'];
      if (message != null && message is String && message.trim().isNotEmpty) {
        if (message.contains('{') && message.contains('}')) {
          final jsonStartIndex = message.indexOf('{');
          final jsonString = message.substring(jsonStartIndex);
          final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
          final innerMessage = jsonData['message'];
          if (innerMessage != null &&
              innerMessage is String &&
              innerMessage.trim().isNotEmpty) {
            return innerMessage.trim();
          }
        }
        return message.toString().replaceAll('\n', ' ').trim();
      }
    } catch (e) {
      print('Error parsing error message: $e');
    }
    return "An unexpected error occurs";
  }

  Future<void> _onFetchTeamReimbursement(FetchTeamReimbursement event,
      Emitter<TeamReimbursementState> emit) async {
    emit(TeamReimbursementLoading());
    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;
      if (uid == null || token == null) {
        sessionBloc.add(SessionExpired());
        emit(TeamReimbursementFailure(
            errorMessage: 'Session expired. Please login again.'));
        return;
      }

      final Map<String, String> headers = {'Authorization': 'Bearer $token'};
      final endpoint =
          '${apiUrlConfig.getTeamReimbursementRequest}?employee_id=$uid';

      final response = await apiService.makeRequest(
        endpoint: endpoint,
        method: 'GET',
        headers: headers,
      );

      if (response['success'] == true) {
        final data = response['data']?['data'] as List<dynamic>? ?? [];
        emit(TeamReimbursementSuccess(reimbursementRequests: data));
      } else {
        emit(TeamReimbursementFailure(
            errorMessage: extractErrorMessage(response)));
      }
    } catch (e) {
      emit(TeamReimbursementFailure(errorMessage: e.toString()));
    }
  }

  Future<void> _onApproveTeamReimbursement(ApproveTeamReimbursement event,
      Emitter<TeamReimbursementState> emit) async {
    emit(TeamReimbursementActionLoading());
    try {
      final String? token = await userSession.token;
      if (token == null) {
        sessionBloc.add(SessionExpired());
        emit(TeamReimbursementActionFailure(
            errorMessage: 'Session expired. Please login again.'));
        return;
      }

      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      final endpoint =
          '${apiUrlConfig.approveTeamReimbursement}${event.reimbursementId}';
      final body = {
        'approve_amount': event.approveAmount,
        'status': 'approved',
      };

      final response = await apiService.makeRequest(
        endpoint: endpoint,
        method: 'POST',
        headers: headers,
        body: body,
      );

      debugPrint('endpoint is $endpoint');
      debugPrint('Team reimbursement request approved : $response');
      if (response['success'] == true) {
        emit(TeamReimbursementActionSuccess(
            message:
            response['message'] ?? 'Reimbursement approved successfully'));
      } else {
        emit(TeamReimbursementActionFailure(
            errorMessage: extractErrorMessage(response)));
      }
    } catch (e) {
      emit(TeamReimbursementActionFailure(errorMessage: e.toString()));
    }
  }

  Future<void> _onRejectTeamReimbursement(RejectTeamReimbursement event,
      Emitter<TeamReimbursementState> emit) async {
    emit(TeamReimbursementActionLoading());
    try {
      final String? token = await userSession.token;
      if (token == null) {
        sessionBloc.add(SessionExpired());
        emit(TeamReimbursementActionFailure(
            errorMessage: 'Session expired. Please login again.'));
        return;
      }

      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      final endpoint =
          '${apiUrlConfig.approveTeamReimbursement}${event.reimbursementId}';
      final body = {
        'status': 'rejected',
      };


      final response = await apiService.makeRequest(
        endpoint: endpoint,
        method: 'POST',
        headers: headers,
        body: body,
      );

      debugPrint('endpoint is $endpoint');
      debugPrint('Team reimbursement request rejected : $response');

      if (response['success'] == true) {
        emit(TeamReimbursementActionSuccess(
            message:
            response['message'] ?? 'Reimbursement rejected successfully'));
      } else {
        emit(TeamReimbursementActionFailure(
            errorMessage: extractErrorMessage(response)));
      }
    } catch (e) {
      emit(TeamReimbursementActionFailure(errorMessage: e.toString()));
    }
  }

  Future<void> _onForwardTeamReimbursement(ForwardTeamReimbursement event,
      Emitter<TeamReimbursementState> emit) async {
    emit(TeamReimbursementActionLoading());
    try {
      final String? uid = await userSession.uid;
      final String? token = await userSession.token;
      if (uid == null || token == null) {
        sessionBloc.add(SessionExpired());
        emit(TeamReimbursementActionFailure(
            errorMessage: 'Session expired. Please login again.'));
        return;
      }

      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      final endpoint =
          '${apiUrlConfig.forwardTeamReimbursement}${event.reimbursementId}';
      final body = {
        'employee_id': uid,
      };

      final response = await apiService.makeRequest(
        endpoint: endpoint,
        method: 'POST',
        headers: headers,
        body: body,
      );

      debugPrint('endpoint is $endpoint');
      debugPrint('Team reimbursement request forwarded : $response');

      if (response['success'] == true) {
        emit(TeamReimbursementActionSuccess(
            message:
            response['message'] ?? 'Reimbursement forwarded successfully'));
      } else {
        emit(TeamReimbursementActionFailure(
            errorMessage: extractErrorMessage(response)));
      }
    } catch (e) {
      emit(TeamReimbursementActionFailure(errorMessage: e.toString()));
    }
  }
}
