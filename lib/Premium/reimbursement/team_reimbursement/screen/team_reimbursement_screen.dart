import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../Configuration/premium_bottom_bar_ios.dart';
import '../../../Dependency_Injection/dependency_injection.dart';
import '../../../SideMenuBar/screen/sidebar.dart';
import '../bloc/team_reimbursement_bloc.dart';

class TeamReimbursementScreen extends StatefulWidget {
  const TeamReimbursementScreen({super.key});

  @override
  State<TeamReimbursementScreen> createState() =>
      _TeamReimbursementScreenState();
}

class _TeamReimbursementScreenState extends State<TeamReimbursementScreen> {
  String? expenseLimit;

  @override
  void initState() {
    super.initState();
    getIt<TeamReimbursementBloc>().add(FetchTeamReimbursement());
    _getExpenseLimit();
  }

  Future<void> _getExpenseLimit() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      expenseLimit = prefs.getString('expenseLimit');
    });
  }

  Future<void> _onRefresh() async {
    getIt<TeamReimbursementBloc>().add(FetchTeamReimbursement());
  }

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return BlocListener<TeamReimbursementBloc, TeamReimbursementState>(
      listener: (context, state) {
        if (state is TeamReimbursementActionLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) =>
            const Center(child: CircularProgressIndicator()),
          );
        } else if (state is TeamReimbursementActionSuccess) {
          Navigator.pop(context); // Dismiss loading
          _showActionResultDialog(state.message, true);
          getIt<TeamReimbursementBloc>().add(FetchTeamReimbursement());
        } else if (state is TeamReimbursementActionFailure) {
          Navigator.pop(context); // Dismiss loading
          _showActionResultDialog(state.errorMessage, false);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text("Team Reimbursement Request",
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
        bottomNavigationBar: bottomBarIos(),
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          child: BlocBuilder<TeamReimbursementBloc, TeamReimbursementState>(
            builder: (context, state) {
              if (state is TeamReimbursementLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is TeamReimbursementSuccess) {
                if (state.reimbursementRequests.isEmpty) {
                  return const Center(
                      child: Text("No team reimbursement requests found."));
                }
                return ListView.builder(
                  itemCount: state.reimbursementRequests.length,
                  itemBuilder: (context, index) {
                    return _buildReimbursementCard(
                        state.reimbursementRequests[index]);
                  },
                );
              } else if (state is TeamReimbursementFailure) {
                return Center(child: Text('No reimbursement requests found',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 14)));
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildReimbursementCard(Map<String, dynamic> request) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    final status = request['status'] ?? 'Pending';
    final Color statusColor = status == "Approved"
        ? Colors.green
        : status == "Pending"
        ? const Color(0xFFD76E71)
        : Colors.orange;

    final Color statusBgColor = statusColor.withOpacity(0.1);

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
                  style: GoogleFonts.poppins(
                      fontSize: 16 * textScaleFactor,
                      fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                "Amount : ${request['amount'] ?? '0'}",
                style: GoogleFonts.poppins(
                    fontSize: 15 * textScaleFactor,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 6),
              Text(request['date'] ?? '',
                  style: GoogleFonts.poppins(
                      fontSize: 15 * textScaleFactor, color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 16),
          if (status == "pending") ...[
            const Divider(color: Colors.grey, thickness: 0.5),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _showForwardDialog(
                      request['request_id'].toString()),
                  child: Text("Forward",
                      style: GoogleFonts.poppins(
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                          fontSize: 13 * textScaleFactor)),
                ),
                TextButton(
                  onPressed: () =>
                      _showRejectDialog(request['request_id'].toString()),
                  child: Text("Reject",
                      style: GoogleFonts.poppins(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 13 * textScaleFactor)),
                ),
                TextButton(
                  onPressed: () => _showAcceptDialog(
                      request['request_id'].toString()),
                  child: Text("Accept",
                      style: GoogleFonts.poppins(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                          fontSize: 13 * textScaleFactor)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showAcceptDialog(String reimbursementId) {
    final TextEditingController amountController = TextEditingController();
    bool hasError = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text('Approve Reimbursement',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Enter Approve Amount:',
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: hasError ? Colors.red : Colors.grey,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: hasError ? Colors.red : Colors.grey,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: hasError ? Colors.red : Colors.blue,
                          width: 2,
                        ),
                      ),
                      errorText:
                      hasError ? "Amount exceeds expense limit : $expenseLimit" : null,
                      contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel', style: TextStyle(
                        color: Colors.red, fontFamily: 'Poppins'))),
                TextButton(
                  onPressed: () {
                    final enteredAmount =
                        double.tryParse(amountController.text) ?? 0;
                    final limit =
                        double.tryParse(expenseLimit ?? "0") ?? 0;

                    if (enteredAmount > limit) {
                      setStateDialog(() {
                        hasError = true;
                      });
                      return;
                    }

                    Navigator.pop(context);
                    getIt<TeamReimbursementBloc>().add(
                      ApproveTeamReimbursement(
                        reimbursementId: reimbursementId,
                        approveAmount: amountController.text,
                      ),
                    );
                  },
                  child: const Text('Approve',
                      style: TextStyle(color: Colors.blue, fontFamily: 'Poppins')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showRejectDialog(String reimbursementId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Reject Reimbursement', style: GoogleFonts.poppins()),
        content: Text('Are you sure you want to reject this request?',
            style: GoogleFonts.poppins()),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('No')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              getIt<TeamReimbursementBloc>().add(RejectTeamReimbursement(
                reimbursementId: reimbursementId,
              ));
            },
            child: Text('Yes', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showForwardDialog(String reimbursementId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Forward Reimbursement', style: GoogleFonts.poppins()),
        content: Text('Are you sure you want to forward this request?',
            style: GoogleFonts.poppins()),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('No')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              getIt<TeamReimbursementBloc>().add(
                  ForwardTeamReimbursement(reimbursementId: reimbursementId));
            },
            child: Text('Yes', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  void _showActionResultDialog(String message, bool isSuccess) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title:
        Text(isSuccess ? 'Success' : 'Error', style: GoogleFonts.poppins()),
        content: Text(message, style: GoogleFonts.poppins()),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }
}