import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../Authentication/User_Information/user_details.dart';
import '../../../Authentication/User_Information/user_session.dart';
import '../../../Configuration/ApiUrlConfig.dart';
import '../../../Configuration/premium_bottom_bar_ios.dart';
import '../../../Dependency_Injection/dependency_injection.dart';
import '../../../SideMenuBar/screen/sidebar.dart';
import '../../../dashboard/location_service.dart';
import '../../../dashboard/screen/dashboard.dart';
import '../bloc/attendance_history_bloc.dart';

class TeamPendingRequestScreen extends StatefulWidget {
  const TeamPendingRequestScreen({super.key});

  @override
  State<TeamPendingRequestScreen> createState() =>
      _TeamPendingRequestScreenState();
}

class _TeamPendingRequestScreenState extends State<TeamPendingRequestScreen> {
  bool isTeamAttendanceSelected = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() {
    if (isTeamAttendanceSelected) {
      getIt<TeamAttendanceHistoryBloc>()
          .add(FetchTeamPendingAttendanceRequest());
    } else {
      getIt<TeamAttendanceHistoryBloc>()
          .add(FetchTeamPendingPastAttendanceRequest());
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Team Attendance Request",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 18 * textScaleFactor,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => HomeScreen(
                  userSession: getIt<UserSession>(),
                  userDetails: getIt<UserDetails>(),
                  apiUrlConfig: getIt<ApiUrlConfig>(),
                  locationService: getIt<LocationService>(),
                ),
              ),
                  (route) => false,
            );
          },
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.black),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
        ],
      ),
      drawer: const CustomSidebar(),
      bottomNavigationBar: bottomBarIos(),
      body: MultiBlocListener(
        listeners: [
          BlocListener<TeamAttendanceHistoryBloc, AttendanceHistoryState>(
            listener: (context, state) {
              if (state is ProcessAttendanceRequestLoading) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) =>
                  const Center(child: CircularProgressIndicator()),
                );
              } else if (state is ProcessAttendanceRequestSuccess) {
                Navigator.pop(context); // Dismiss loading
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.green),
                );
                _fetchData(); // Refresh list
              } else if (state is ProcessAttendanceRequestFailure) {
                Navigator.pop(context); // Dismiss loading
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(state.errorMessage),
                      backgroundColor: Colors.red),
                );
              }
            },
          ),
        ],
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildToggleButton(
                      "Team attendance",
                      isTeamAttendanceSelected,
                          () {
                        setState(() {
                          isTeamAttendanceSelected = true;
                          _fetchData();
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildToggleButton(
                      "Team past attendance",
                      !isTeamAttendanceSelected,
                          () {
                        setState(() {
                          isTeamAttendanceSelected = false;
                          _fetchData();
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<TeamAttendanceHistoryBloc,
                  AttendanceHistoryState>(
                builder: (context, state) {
                  if (state is TeamPendingAttendanceRequestLoading ||
                      state is TeamPendingPastAttendanceRequestLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is TeamPendingAttendanceRequestSuccess ||
                      state is TeamPendingPastAttendanceRequestSuccess) {
                    final requests =
                    state is TeamPendingAttendanceRequestSuccess
                        ? state.attendanceHistory
                        : (state as TeamPendingPastAttendanceRequestSuccess)
                        .attendanceHistory;

                    if (requests.isEmpty) {
                      return Center(
                        child: Text(
                          "No pending requests found",
                          style: GoogleFonts.poppins(
                              fontSize: 16 * textScaleFactor),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        return isTeamAttendanceSelected
                            ? _buildTeamAttendanceCard(requests[index])
                            : _buildRequestCard(requests[index]);
                      },
                    );
                  } else if (state is TeamPendingAttendanceRequestFailure ||
                      state is TeamPendingPastAttendanceRequestFailure) {
                    final error = state is TeamPendingAttendanceRequestFailure
                        ? state.errorMessage
                        : (state as TeamPendingPastAttendanceRequestFailure)
                        .errorMessage;
                    return Center(child: Text(error));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _processRequest(String employeeId, String status, String attendanceId) {
    getIt<TeamAttendanceHistoryBloc>().add(ProcessAttendanceRequest(
        employeeId: employeeId,
        status: status,
        attendanceId: attendanceId
    ));
  }

  void _processTeamAction(String employeeId, String action, String logId) {
    getIt<TeamAttendanceHistoryBloc>().add(ProcessTeamAttendanceAction(
      employeeId: employeeId,
      action: action,
      requestIds: [logId],
    ));
  }

  Widget _buildToggleButton(String text, bool isSelected, VoidCallback onTap) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFCCD8FF) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(32),
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 12 * textScaleFactor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildTeamAttendanceCard(Map<String, dynamic> request) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    final employee = request['employee'] as Map<String, dynamic>?;
    final String firstName = employee?['first_name'] ?? 'Unknown';
    final String lastName = employee?['last_name'] ?? '';
    final String fullName = "$firstName $lastName".trim();
    final String logId = request['log_id']?.toString() ?? '';
    final String employeeId =
        request['employee_id']?.toString() ?? employee?['id']?.toString() ?? '';

    String logDate = 'N/A';
    if (request['log_date'] != null) {
      try {
        DateTime date = DateTime.parse(request['log_date']);
        logDate = DateFormat('dd MMM yyyy').format(date);
      } catch (e) {
        logDate = request['attendance_date'].toString().split('T')[0];
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fullName,
            style: GoogleFonts.poppins(
              color: const Color(0xFF0F3E6B),
              fontSize: 16 * textScaleFactor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                "Date: ",
                style: GoogleFonts.poppins(
                  fontSize: 13 * textScaleFactor,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              Expanded(
                child: Text(
                  logDate,
                  style: GoogleFonts.poppins(
                    fontSize: 13 * textScaleFactor,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDottedLine(),
          const SizedBox(height: 8),
          Theme(
            data: Theme.of(context).copyWith(
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            child: Wrap(
              spacing: 4,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: () =>
                      _processTeamAction(employeeId, 'full_day', logId),
                  child: Text(
                    "Full Day",
                    style: GoogleFonts.poppins(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                      fontSize: 12 * textScaleFactor,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _processTeamAction(employeeId, 'half_day', logId),
                  child: Text(
                    "Half Day",
                    style: GoogleFonts.poppins(
                      color: Colors.green.shade300,
                      fontWeight: FontWeight.w600,
                      fontSize: 12 * textScaleFactor,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _processTeamAction(employeeId, 'accept_all', logId),
                  child: Text(
                    "Accept (Not Payable)",
                    style: GoogleFonts.poppins(
                      color: Colors.blue,
                      fontWeight: FontWeight.w600,
                      fontSize: 12 * textScaleFactor,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _processTeamAction(employeeId, 'reject', logId),
                  child: Text(
                    "Reject",
                    style: GoogleFonts.poppins(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                      fontSize: 12 * textScaleFactor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTo12Hour(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty || timeStr == 'null') return 'N/A';
    try {
      if (timeStr.contains('T')) {
        DateTime dt = DateTime.parse(timeStr);
        return DateFormat('hh:mm a').format(dt);
      }
      DateTime dt = DateFormat("HH:mm:ss").parse(timeStr);
      return DateFormat('hh:mm a').format(dt);
    } catch (e) {
      try {
        DateTime dt = DateFormat("HH:mm").parse(timeStr!);
        return DateFormat('hh:mm a').format(dt);
      } catch (e2) {
        return timeStr!;
      }
    }
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    final employee = request['employee'] as Map<String, dynamic>?;
    final String firstName = employee?['first_name'] ?? 'Unknown';
    final String attendanceId = request['attendance_id'].toString();
    final String lastName = employee?['last_name'] ?? '';
    final String fullName = "$firstName $lastName".trim();

    String formattedDate = 'N/A';
    String upToDate = 'N/A';
    if (request['attendance_date'] != null) {
      try {
        DateTime date = DateTime.parse(request['attendance_date']);
        formattedDate = DateFormat('dd MMM yyyy').format(date);
      } catch (e) {
        formattedDate = request['attendance_date'].toString().split('T')[0];
      }
    }

    if (request['attendance_upto'] != null) {
      try {
        DateTime date = DateTime.parse(request['attendance_upto']);
        upToDate = DateFormat('dd MMM yyyy').format(date);
      } catch (e) {
        upToDate = request['attendance_upto'].toString().split('T')[0];
      }
    }

    final String employeeId =
        request['employee_id']?.toString() ?? employee?['id']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC5C6CC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                fullName,
                style: GoogleFonts.poppins(
                  color: Color(0xFF0F3E6B),
                  fontSize: 16 * textScaleFactor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                "Date From : ",
                style: GoogleFonts.poppins(
                    fontSize: 14 * textScaleFactor, color: Colors.grey[700]),
              ),
              Text(
                formattedDate,
                style: GoogleFonts.poppins(
                    fontSize: 14 * textScaleFactor, color: Colors.grey[700]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                "Date Upto : ",
                style: GoogleFonts.poppins(
                    fontSize: 14 * textScaleFactor, color: Colors.grey[700]),
              ),
              Text(
                upToDate,
                style: GoogleFonts.poppins(
                    fontSize: 14 * textScaleFactor, color: Colors.grey[700]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDottedLine(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  _processRequest(employeeId, 'Present', attendanceId);
                },
                child: Text(
                  "Full Day",
                  style: GoogleFonts.poppins(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                    fontSize: 14 * textScaleFactor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  _processRequest(employeeId, 'Half Day', attendanceId);
                },
                child: Text(
                  "Half Day",
                  style: GoogleFonts.poppins(
                    color: Colors.green.shade300,
                    fontWeight: FontWeight.w600,
                    fontSize: 14 * textScaleFactor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  _processRequest(employeeId, 'Rejected', attendanceId);
                },
                child: Text(
                  "Reject",
                  style: GoogleFonts.poppins(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 14 * textScaleFactor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDottedLine() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 4.0;
        const dashSpace = 4.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return const SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Color(0xFFC5C6CC)),
              ),
            );
          }),
        );
      },
    );
  }
}
