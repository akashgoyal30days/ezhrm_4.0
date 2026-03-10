import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ezhrm/Premium/Attendance/Attendance_history/bloc/attendance_history_bloc.dart';
import 'package:ezhrm/Premium/Attendance/Get_Today_Attendance/bloc/get_today_attendance_bloc.dart';
import 'package:ezhrm/Premium/Attendance/Request_Today_Attendance/bloc/req_today_attendance_bloc.dart';
import 'package:ezhrm/Premium/Attendance/Week_Off/bloc/week_off_bloc.dart';
import 'package:ezhrm/Premium/Attendance/geoLocation/geo_location_bloc.dart';
import 'package:ezhrm/Premium/Attendance/mark_attendance/bloc/mark_attendance_bloc.dart';
import 'package:ezhrm/Premium/Attendance/req_past_attendance/bloc/req_past_attendance_bloc.dart';
import 'package:ezhrm/Premium/Authentication/bloc/auth_bloc.dart';
import 'package:ezhrm/Premium/CSR/View_status/bloc/view_activity_status_bloc.dart';
import 'package:ezhrm/Premium/CSR/post_activity/bloc/post_csr_activity_bloc.dart';
import 'package:ezhrm/Premium/Comp_off/add_comp_off/bloc/add_comp_off_bloc.dart';
import 'package:ezhrm/Premium/Comp_off/show_comp_off/bloc/show_comp_off_bloc.dart';
import 'package:ezhrm/Premium/Contact_Us/bloc/contact_us_bloc.dart';
import 'package:ezhrm/Premium/Dependency_Injection/dependency_injection.dart';
import 'package:ezhrm/Premium/Documents/Get_Document_Type/bloc/get_document_type_bloc.dart';
import 'package:ezhrm/Premium/Documents/upload_documents/bloc/upload_documents_bloc.dart';
import 'package:ezhrm/Premium/Documents/view_documents/bloc/view_doucments_bloc.dart';
import 'package:ezhrm/Premium/Face_Recognition/upload_images/bloc/upload_images_bloc.dart';
import 'package:ezhrm/Premium/Face_Recognition/upload_image_status/bloc/upload_image_status_bloc.dart';
import 'package:ezhrm/Premium/Fetch_Notification/fetch_notification_bloc.dart';
import 'package:ezhrm/Premium/Get_Permissions/bloc/get_permission_bloc.dart';
import 'package:ezhrm/Premium/Get_Role_Permissions/bloc/get_role_permission_bloc.dart';
import 'package:ezhrm/Premium/Holiday/bloc/holiday_bloc.dart';
import 'package:ezhrm/Premium/Payslip/bloc/get_pay_slip_bloc.dart';
import 'package:ezhrm/Premium/Policy/bloc/policy_bloc.dart';
import 'package:ezhrm/Premium/SessionHandling/session_bloc.dart';
import 'package:ezhrm/Premium/Task_management/assigned_work/bloc/assigned_work_bloc.dart';
import 'package:ezhrm/Premium/Task_management/to_do_list/bloc/to_do_list_bloc.dart';
import 'package:ezhrm/Premium/Task_management/work_reporting/bloc/work_reporting_bloc.dart';
import 'package:ezhrm/Premium/Tracking_Location/bloc/tracking_location_bloc.dart';
import 'package:ezhrm/Premium/advance_salary/bloc/advance_salary_bloc.dart';
import 'package:ezhrm/Premium/apply_loan/bloc/apply_loan_bloc.dart';
import 'package:ezhrm/Premium/change_password/bloc/change_password_bloc.dart';
import 'package:ezhrm/Premium/feedback/bloc/feedback_bloc.dart';
import 'package:ezhrm/Premium/leave/Apply_leave/bloc/apply_leave_bloc.dart';
import 'package:ezhrm/Premium/leave/Employee_Leave_quota/bloc/leave_quota_bloc.dart';
import 'package:ezhrm/Premium/leave/Get_Leave_Types/bloc/get_leave_quota_bloc.dart';
import 'package:ezhrm/Premium/leave/Leave_status/bloc/leave_status_bloc.dart';
import 'package:ezhrm/Premium/leave/team_leave/approve_team_leave/approve_team_leave_bloc.dart';
import 'package:ezhrm/Premium/leave/team_leave/delete_team_leave/delete_team_leave_bloc.dart';
import 'package:ezhrm/Premium/leave/team_leave/forward_team_leave/forward_team_leave_bloc.dart';
import 'package:ezhrm/Premium/leave/team_leave/get_team_leave/bloc/get_team_leave_bloc.dart';
import 'package:ezhrm/Premium/premium_version_routes.dart';
import 'package:ezhrm/Premium/premium_version_theme.dart';
import 'package:ezhrm/Premium/profile/show_user_profile/bloc/profile_bloc.dart';
import 'package:ezhrm/Premium/profile/update_user_profile/bloc/update_user_profile_bloc.dart';
import 'package:ezhrm/Premium/reimbursement/bloc/reimbursement_bloc.dart';
import 'package:ezhrm/Premium/reimbursement/get_expense_bloc/get_expense_bloc.dart';
import 'package:ezhrm/Premium/reimbursement/get_customers_bloc/get_customers_bloc.dart';
import 'package:ezhrm/Premium/reimbursement/team_reimbursement/bloc/team_reimbursement_bloc.dart';
import 'package:ezhrm/Premium/work_from_home/bloc/work_from_home_bloc.dart';
import 'package:ezhrm/Premium/utils/error_handler.dart';
import 'package:ezhrm/premium_app_entry.dart';

class PremiumAppWrapper extends StatelessWidget {
  const PremiumAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final DebugRouteObserver debugRouteObserver = DebugRouteObserver();

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<AuthBloc>()),
        BlocProvider<ViewDocumentsBloc>.value(value: getIt<ViewDocumentsBloc>()),
        BlocProvider<GetDocumentTypeBloc>(create: (context) => getIt<GetDocumentTypeBloc>()),
        BlocProvider.value(value: getIt<HolidayBloc>()),
        BlocProvider.value(value: getIt<ContactUsBloc>()),
        BlocProvider.value(value: getIt<ToDoListBloc>()),
        BlocProvider.value(value: getIt<AssignedWorkBloc>()),
        BlocProvider.value(value: getIt<AdvanceSalaryBloc>()),
        BlocProvider.value(value: getIt<ApproveTeamLeaveBloc>()),
        BlocProvider.value(value: getIt<DeleteTeamLeaveBloc>()),
        BlocProvider.value(value: getIt<ForwardTeamLeaveBloc>()),
        BlocProvider.value(value: getIt<GetTeamLeaveBloc>()),
        BlocProvider.value(value: getIt<TeamReimbursementBloc>()),
        BlocProvider.value(value: getIt<TeamAttendanceHistoryBloc>()),
        BlocProvider.value(value: getIt<GetAllPendingRequestBloc>()),
        BlocProvider.value(value: getIt<ApplyLoanBloc>()),
        BlocProvider.value(value: getIt<LeaveStatusBloc>()),
        BlocProvider<UploadDocumentsBloc>(create: (context) => getIt<UploadDocumentsBloc>()),
        BlocProvider.value(value: getIt<UpdateUserProfileBloc>()),
        BlocProvider.value(value: getIt<AddCompOffBloc>()),
        BlocProvider.value(value: getIt<ShowCompOffBloc>()),
        BlocProvider.value(value: getIt<WorkFromHomeBloc>()),
        BlocProvider.value(value: getIt<FetchLeaveSettingBloc>()),
        BlocProvider.value(value: getIt<PolicyBloc>()),
        BlocProvider.value(value: getIt<GetLeaveQuotaBloc>()),
        BlocProvider.value(value: getIt<WeekOffBloc>()),
        BlocProvider.value(value: getIt<ViewActivityStatusBloc>()),
        BlocProvider.value(value: getIt<ApplyLeaveBloc>()),
        BlocProvider.value(value: getIt<ChangePasswordBloc>()),
        BlocProvider.value(value: getIt<PostCsrActivityBloc>()),
        BlocProvider.value(value: getIt<UploadImagesBloc>()),
        BlocProvider.value(value: getIt<ReimbursementBloc>()),
        BlocProvider.value(value: getIt<GetTodayAttendanceLogsBloc>()),
        BlocProvider.value(value: getIt<ReqPastAttendanceBloc>()),
        BlocProvider.value(value: getIt<MarkAttendanceBloc>()),
        BlocProvider.value(value: getIt<TrackingLocationBloc>()),
        BlocProvider.value(value: getIt<FetchNotificationBloc>()),
        BlocProvider.value(value: getIt<LeaveQuotaBloc>()),
        BlocProvider.value(value: getIt<WorkReportingBloc>()),
        BlocProvider.value(value: getIt<AttendanceHistoryBloc>()),
        BlocProvider.value(value: getIt<ProfileBloc>()),
        BlocProvider.value(value: getIt<GetPermissionBloc>()),
        BlocProvider.value(value: getIt<GetRolePermissionBloc>()),
        BlocProvider.value(value: getIt<GetExpenseBloc>()),
        BlocProvider.value(value: getIt<GetCustomersBloc>()),
        BlocProvider.value(value: getIt<UploadImageStatusBloc>()),
        BlocProvider.value(value: getIt<GeoLocationBloc>()),
        BlocProvider.value(value: getIt<GetTodayAttendanceBloc>()),
        BlocProvider.value(value: getIt<GetPaySlipBloc>()),
        BlocProvider.value(value: getIt<CheckPaySlipBloc>()),
        BlocProvider.value(value: getIt<SessionBloc>()),
        BlocProvider.value(value: getIt<FeedbackBloc>()),
        BlocProvider.value(value: getIt<ReqTodayAttendanceBloc>()),
        BlocProvider.value(value: getIt<RequTodayAttendanceBloc>()),
        BlocProvider.value(value: getIt<DeleteBloc>()),
      ],
      child: MaterialApp(
        navigatorKey: GlobalErrorHandler.navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'EZHRM Premium',
        theme: PremiumTheme.theme,
        themeMode: ThemeMode.light,
        navigatorObservers: [debugRouteObserver],
        routes: PremiumVersionRoutes.routes,
        home: const NewAppEntry(),
      ),
    );
  }
}
