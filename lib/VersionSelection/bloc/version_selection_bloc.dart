import '../../utils/logger.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Premium/Configuration/ApiService.dart';
import '../../Premium/Configuration/ApiUrlConfig.dart';

part 'version_selection_event.dart';
part 'version_selection_state.dart';

class VersionSelectionBloc
    extends Bloc<VersionSelectionEvent, VersionSelectionState> {
  final ApiService apiService;
  final ApiUrlConfig apiUrlConfig;

  VersionSelectionBloc({
    required this.apiService,
    required this.apiUrlConfig,
  }) : super(VersionSelectionInitial()) {
    on<CheckEmailVersion>(_onCheckEmailVersion);
  }

  Future<void> _onCheckEmailVersion(
      CheckEmailVersion event, Emitter<VersionSelectionState> emit) async {
    emit(VersionSelectionLoading());

    try {
      // Assuming there's an endpoint for checking version by email.
      // If not, we might need to adjust this.
      debugPrint(
          'Requested url is ${apiUrlConfig.checkVersion}?cron_key=${apiUrlConfig.cronKey}');
      final response = await apiService.makeRequest(
        endpoint:
            '${apiUrlConfig.checkVersion}?cron_key=${apiUrlConfig.cronKey}', // Placeholder endpoint
        method: 'POST',
        body: {
          'email': event.email,
        },
      );

      printLog('Response received for version selection api: $response');
      if (response['success'] == true) {
        final version = response['data']['version_status'];
        if(version != 'Not exist'){
          final isSocialLogin = event.isSocialLogin;

          // Save to SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('app_version', version);
          await prefs.setString('userEmail', event.email);
          await prefs.setBool('is_social_login', isSocialLogin);

          emit(VersionSelectionSuccess(version, isSocialLogin: isSocialLogin));
        }

        else{
          emit(VersionSelectionFailure(response['data']['message'] ?? 'Failed to check version'));
        }
      } else {
        emit(VersionSelectionFailure(
            response['message'] ?? 'Failed to check version'));
      }
    } catch (e) {
      emit(VersionSelectionFailure('An unexpected error occurred: $e'));
    }
  }
}
