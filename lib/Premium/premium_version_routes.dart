import 'package:ezhrm/Premium/reimbursement/screen/reinbursement_screen.dart';
import 'package:ezhrm/Premium/reimbursement/screen/show_reimbursement_history.dart';
import 'package:ezhrm/Premium/reimbursement/team_reimbursement/screen/team_reimbursement_screen.dart';
import 'package:ezhrm/Premium/work_from_home/screen/show_wfh.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'Attendance/Attendance_history/screen/attendance_history_screen.dart';
import 'Attendance/Attendance_history/screen/team_attendance_history.dart';
import 'Attendance/Attendance_history/screen/team_pending_request_screen.dart';
import 'Attendance/Request_Today_Attendance/screen/ReqAttendanceScreen.dart';
import 'Attendance/mark_attendance/screen/mark_attendance_screen.dart';
import 'Attendance/req_past_attendance/screen/req_past_history.dart';
import 'Authentication/User_Information/user_details.dart';
import 'Authentication/User_Information/user_session.dart';
import 'CSR/View_status/screen/view_csr_activity_status_screen.dart';
import 'CSR/post_activity/screen/post_activity.dart';
import 'CSR/view_activity/bloc/view_csr_activity_bloc.dart';
import 'CSR/view_activity/screen/view_csr_activity_screen.dart';
import 'Comp_off/add_comp_off/bloc/add_comp_off_bloc.dart';
import 'Comp_off/add_comp_off/screen/add_comp_off.dart';
import 'Comp_off/show_comp_off/screen/comp_off_history.dart';
import 'Configuration/ApiService.dart';
import 'Configuration/ApiUrlConfig.dart';
import 'Contact_Us/screen/contact_us.dart';
import 'Dependency_Injection/dependency_injection.dart';
import 'Documents/upload_documents/screen/upload_documents.dart';
import 'Documents/view_documents/screen/view_document.dart';
import 'Face_Recognition/upload_images/screen/face_recognition.dart';
import 'Holiday/screen/holiday_screen.dart';
import 'Payslip/screen/GetPaySlip.dart';
import 'Policy/screen/policy_screen.dart';
import 'SessionHandling/session_bloc.dart';
import 'Task_management/assigned_work/screen/assigned_work_screen.dart';
import 'Task_management/to_do_list/bloc/to_do_list_bloc.dart';
import 'Task_management/to_do_list/screen/to_do_screen.dart';
import 'Task_management/work_reporting/screen_1/work_reporting_screen.dart';
import 'advance_salary/screen/advance_salary_screen.dart';
import 'apply_loan/screen/apply_loan.dart';
import 'apply_loan/screen/show_apply_loan.dart';
import 'dashboard/location_service.dart';
import 'dashboard/screen/dashboard.dart';
import 'feedback/feedback_screen.dart';
import 'leave/Apply_leave/bloc/apply_leave_bloc.dart';
import 'leave/Apply_leave/screen/apply_leave.dart';
import 'leave/Employee_Leave_quota/screen/leave_quota_screen.dart';
import 'leave/Leave_status/bloc/leave_status_bloc.dart';
import 'leave/Leave_status/screen/leave_status_screen.dart';
import 'leave/team_leave/get_team_leave/screen/get_team_leave_screen.dart';

class PremiumVersionRoutes {
  static final routes = <String, WidgetBuilder>{
    '/dashboard': (_) => HomeScreen(
      userSession: getIt<UserSession>(),
      userDetails: getIt<UserDetails>(),
      apiUrlConfig: getIt<ApiUrlConfig>(),
      locationService: getIt<LocationService>(),
    ),
    '/mark-attendance': (_) => CheckInScreen(
      userSession: getIt<UserSession>(),
      userDetails: getIt<UserDetails>(),
      apiUrlConfig: getIt<ApiUrlConfig>(),
      isCheckOutMode: false,
    ),
    '/attendance-history': (_) => AttendanceHistoryPage(),
    '/post-activity': (_) => const PostCsrActivityScreen(),
    '/upload-documents': (_) => const UploadDocumentScreen(),
    '/apply-leave': (_) => BlocProvider.value(
      value: getIt<ApplyLeaveBloc>(),
      child: ApplyLeavePage(),
    ),
    '/holiday-list': (_) => HolidayListScreen(),
    '/work-from-home': (_) => WorkFromHomeScreen(),
    '/team-attendance-history': (_) => TeamAttendanceHistoryPage(),
    '/team-attendance-request': (_) => TeamPendingRequestScreen(),
    '/team-leave-request': (_) => GetTeamLeaveScreen(),
    '/team-reimbursement-request': (_) => const TeamReimbursementScreen(),
    '/view-document': (_) => ViewDocumentScreen(),
    '/leave-quota': (_) => LeaveQuotaScreen(),
    '/leave-status': (_) => BlocProvider.value(
      value: getIt<LeaveStatusBloc>(),
      child: LeaveStatusScreen(),
    ),
    '/comp-off': (_) => BlocProvider.value(
      value: getIt<AddCompOffBloc>(),
      child: CompOffScreen(),
    ),
    '/show-comp-off': (_) => CompOffHistoryScreen(),
    '/feedback': (_) => FeedbackScreen(),
    '/request-past-attendance': (_) => ReqPastAttendanceHistoryScreen(),
    '/reimbursement': (_) => ApplyReimbursementScreen(
        userSession: getIt<UserSession>(), userDetails: getIt<UserDetails>()),
    '/getReimbursement': (_) => ReimbursementHistoryScreen(),
    '/contact-us': (_) => ContactUsScreen(),
    '/salary-slip': (_) => PaySlipScreen(apiUrlConfig: getIt<ApiUrlConfig>()),
    '/face-recognition': (_) => FaceRecognitionScreen(),
    '/apply-loan': (_) => ApplyLoanScreen(),
    '/show-loan': (_) => ShowApplyLoanScreen(
        userSession: getIt<UserSession>(), userDetails: getIt<UserDetails>()),
    '/policy': (_) => PoliciesScreen(),
    '/to-do': (_) => BlocProvider.value(
      value: getIt<ToDoListBloc>(),
      child: ToDoListScreen(),
    ),
    '/assigned-work': (_) => AssignWorkScreen(),
    '/work-reporting': (_) => WorkReportingScreen(),
    '/request-attendance': (_) => RequestAttendanceScreen(),
    '/advance-salary-screen': (_) => AdvanceSalaryScreen(),
    '/view-csr-activity-status': (_) => ViewCsrActivityStatusScreen(),
    '/view-csr-activity': (context) => BlocProvider(
      create: (_) => ViewCsrActivityBloc(
        apiService:
        getIt<ApiService>(), // or however you provide your dependencies
        userSession: getIt<UserSession>(),
        apiUrlConfig: getIt<ApiUrlConfig>(),
        sessionBloc: BlocProvider.of<SessionBloc>(context),
      )..add(ViewCsrActivity()), // Optional: fetch data immediately
      child: const ViewCsrActivityScreen(),
    ),
  };
}

