import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../Authentication/User_Information/user_details.dart';
import '../../../../Authentication/User_Information/user_session.dart';
import '../../../../Authentication/bloc/auth_bloc.dart';
import '../../../../Authentication/screen/login_screen.dart';
import '../../../../Configuration/ApiUrlConfig.dart';
import '../../../../Dependency_Injection/dependency_injection.dart';
import '../../../../SessionHandling/session_bloc.dart';
import '../../../../SideMenuBar/screen/sidebar.dart';
import '../../approve_team_leave/approve_team_leave_bloc.dart';
import '../../delete_team_leave/delete_team_leave_bloc.dart';
import '../../forward_team_leave/forward_team_leave_bloc.dart';
import '../bloc/get_team_leave_bloc.dart';

class GetTeamLeaveScreen extends StatefulWidget {
  const GetTeamLeaveScreen({super.key});

  @override
  State<GetTeamLeaveScreen> createState() => _GetTeamLeaveScreenState();
}

class _GetTeamLeaveScreenState extends State<GetTeamLeaveScreen> {
  @override
  void initState() {
    super.initState();
    getIt<GetTeamLeaveBloc>().add(GetTeamLeave());
  }

  Future<void> _onRefresh() async {
    getIt<GetTeamLeaveBloc>().add(GetTeamLeave());
  }

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return MultiBlocListener(
      listeners: [
        BlocListener<SessionBloc, SessionState>(
          listener: (context, state) {
            if (state is SessionExpiredState || state is UserNotFoundState) {
              getIt<UserSession>().clearUserCredentials();
              getIt<UserDetails>().clearUserDetails();
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Session expired. Please login again.'),
                  backgroundColor: Colors.red,
                ),
              );
              Future.delayed(const Duration(seconds: 2), () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(
                      userSession: getIt<UserSession>(),
                      userDetails: getIt<UserDetails>(),
                      apiUrlConfig: getIt<ApiUrlConfig>(),
                    ),
                  ),
                      (route) => false,
                );
              });
            }
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is LogoutSuccess) {
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logged out successfully.'),
                  backgroundColor: Color(0xFF416CAF),
                ),
              );
              Future.delayed(const Duration(seconds: 2), () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(
                      userSession: getIt<UserSession>(),
                      userDetails: getIt<UserDetails>(),
                      apiUrlConfig: getIt<ApiUrlConfig>(),
                    ),
                  ),
                      (route) => false,
                );
              });
            }
          },
        ),
        BlocListener<ApproveTeamLeaveBloc, ApproveTeamLeaveState>(
          listener: (context, state) {
            if (state is ApproveTeamLeaveSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Leave approved successfully"), backgroundColor: Colors.green),
              );
              getIt<GetTeamLeaveBloc>().add(GetTeamLeave());
            } else if (state is ApproveTeamLeaveFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage), backgroundColor: Colors.red),
              );
            }
          },
        ),
        BlocListener<DeleteTeamLeaveBloc, DeleteTeamLeaveState>(
          listener: (context, state) {
            if (state is DeleteTeamLeaveSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Leave rejected successfully"), backgroundColor: Colors.green),
              );
              getIt<GetTeamLeaveBloc>().add(GetTeamLeave());
            } else if (state is DeleteTeamLeaveFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage), backgroundColor: Colors.red),
              );
            }
          },
        ),
        BlocListener<ForwardTeamLeaveBloc, ForwardTeamLeaveState>(
          listener: (context, state) {
            if (state is ForwardTeamLeaveSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Leave forwarded successfully"), backgroundColor: Colors.green),
              );
              getIt<GetTeamLeaveBloc>().add(GetTeamLeave());
            } else if (state is ForwardTeamLeaveFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage), backgroundColor: Colors.red),
              );
            }
          },
        ),
      ],
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              title: Text("Team Leave Request",
                  style: GoogleFonts.poppins(
                      color: Colors.black,
                      fontSize: 18 * textScaleFactor,
                      fontWeight: FontWeight.w600)),
              backgroundColor: Colors.white,
              centerTitle: true,
              elevation: 0,
              leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                  onPressed: () => Navigator.pop(context)),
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
            body: RefreshIndicator(
              onRefresh: _onRefresh,
              child: BlocBuilder<GetTeamLeaveBloc, GetTeamLeaveState>(
                builder: (context, state) {
                  if (state is GetTeamLeaveLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is GetTeamLeaveSuccess) {
                    if (state.leaveRequests.isEmpty) {
                      return const Center(child: Text("No team leave requests found."));
                    }
                    return ListView.builder(
                      itemCount: state.leaveRequests.length,
                      itemBuilder: (context, index) {
                        return _buildLeaveRequestCard(state.leaveRequests[index]);
                      },
                    );
                  } else if (state is GetTeamLeaveFailure) {
                    return Center(child: Text('No leave requests'));
                  }
                  return const Center(child: Text("Initial State"));
                },
              ),
            ),
          ),
          // Loading Overlay for Actions
          BlocBuilder<ApproveTeamLeaveBloc, ApproveTeamLeaveState>(
            builder: (context, approveState) {
              return BlocBuilder<DeleteTeamLeaveBloc, DeleteTeamLeaveState>(
                builder: (context, deleteState) {
                  return BlocBuilder<ForwardTeamLeaveBloc, ForwardTeamLeaveState>(
                    builder: (context, forwardState) {
                      if (approveState is ApproveTeamLeaveLoading ||
                          deleteState is DeleteTeamLeaveLoading ||
                          forwardState is ForwardTeamLeaveLoading) {
                        return Container(
                          color: Colors.black26,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveRequestCard(Map<String, dynamic> request) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    final status = request['status'] ?? 'Pending';
    final Color statusColor = status == "Approved"
        ? Colors.green
        : status == "Pending"
        ? const Color(0xFFD76E71)
        : Colors.orange;

    final Color statusBgColor = statusColor.withOpacity(0.1);

    DateTime startDate = DateTime.parse(request['start_date']);
    DateTime endDate = DateTime.parse(request['end_date']);
    String formattedStartDate = DateFormat('MMM dd, yyyy').format(startDate);
    String formattedEndDate = DateFormat('MMM dd, yyyy').format(endDate);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request['employee_name'] ?? 'Unknown Employee',
                  style: GoogleFonts.poppins(fontSize: 16 * textScaleFactor, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.poppins(
                    color: statusColor,
                    fontSize: 12 * textScaleFactor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            request['leave_name'] ?? 'Leave',
            style: GoogleFonts.poppins(fontSize: 14 * textScaleFactor, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                "${request['total_days']} Days",
                style: GoogleFonts.poppins(fontSize: 13 * textScaleFactor, color: Colors.black87),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.circle, size: 6, color: Colors.grey),
              const SizedBox(width: 6),
              Text("$formattedStartDate - $formattedEndDate",
                  style: GoogleFonts.poppins(fontSize: 13 * textScaleFactor, color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 12),
          Text("Reason:", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13 * textScaleFactor)),
          const SizedBox(height: 4),
          Text(
            request['reason'] ?? 'No reason provided',
            style: GoogleFonts.poppins(fontSize: 14 * textScaleFactor, color: Colors.black87),
          ),
          const SizedBox(height: 16),
          if (status == "Pending") ...[
            const Divider(color: Colors.grey, thickness: 0.5),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _showForwardDialog(request['leave_application_id']),
                  child: Text("Forward", style: GoogleFonts.poppins(color: Colors.blue, fontWeight: FontWeight.w600, fontSize: 13 * textScaleFactor)),
                ),
                TextButton(
                  onPressed: () => _showRejectDialog(request['leave_application_id']),
                  child: Text("Reject", style: GoogleFonts.poppins(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 13 * textScaleFactor)),
                ),
                TextButton(
                  onPressed: () => _showAcceptDialog(request['leave_application_id']),
                  child: Text("Accept", style: GoogleFonts.poppins(color: Colors.green, fontWeight: FontWeight.w600, fontSize: 13 * textScaleFactor)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showAcceptDialog(int leaveId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Accept Leave', style: GoogleFonts.poppins()),
        content: Text('Are you sure you want to accept this leave request?', style: GoogleFonts.poppins()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('No')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              String approvedAt = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
              getIt<ApproveTeamLeaveBloc>().add(ApproveTeamLeave(
                leaveId: leaveId.toString(),
                approvedAt: approvedAt,
              ));
            },
            child: Text('Yes', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(int leaveId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reject Leave', style: GoogleFonts.poppins()),
        content: Text('Are you sure you want to reject this leave request?', style: GoogleFonts.poppins()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('No')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              String approvedAt = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
              getIt<DeleteTeamLeaveBloc>().add(DeleteTeamLeave(
                leaveId: leaveId.toString(),
                approvedAt: approvedAt,
              ));
            },
            child: Text('Yes', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showForwardDialog(int leaveId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Forward Leave', style: GoogleFonts.poppins()),
        content: Text('Are you sure you want to forward this leave request?', style: GoogleFonts.poppins()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('No')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              getIt<ForwardTeamLeaveBloc>().add(ForwardTeamLeave(leaveId: leaveId.toString()));
            },
            child: Text('Yes', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }
}