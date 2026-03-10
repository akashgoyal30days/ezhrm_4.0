import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';

import '../../../Configuration/premium_bottom_bar_ios.dart';
import '../../../Dependency_Injection/dependency_injection.dart';
import '../../../SideMenuBar/screen/sidebar.dart';
import '../../../success_dialog.dart';
import '../../Apply_leave/bloc/apply_leave_bloc.dart';
import '../../Leave_status/screen/leave_status_screen.dart';
import '../bloc/apply_lwp_bloc.dart';

class ApplyLWPScreen extends StatefulWidget {
  const ApplyLWPScreen({super.key});

  @override
  State<ApplyLWPScreen> createState() => _ApplyLWPScreenState();
}

class _ApplyLWPScreenState extends State<ApplyLWPScreen> {
  final _formKey = GlobalKey<FormState>();

  String? selectedLeaveCreditType;
  DateTime? fromDate;
  DateTime? toDate;
  TextEditingController reasonController = TextEditingController();
  TextEditingController totalDaysController = TextEditingController();

  List<String> leaveCreditTypes = ['Full Day', 'Half Day'];
  String? leaveSetting;

  @override
  void initState() {
    super.initState();
    getIt<FetchLeaveSettingBloc>().add(LeaveSetting());
  }

  String formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  void _calculateTotalDays() {
    if (selectedLeaveCreditType == 'Half Day') {
      totalDaysController.text = '0.5';
    } else if (selectedLeaveCreditType == 'Short Leave') {
      totalDaysController.text = '0.25';
    } else if (fromDate != null && toDate != null) {
      if (toDate!.isBefore(fromDate!)) {
        totalDaysController.text = '0';
      } else {
        int days = countDaysExcludingSundays(fromDate!, toDate!);
        totalDaysController.text = days.toString();
      }
    } else {
      totalDaysController.text = '';
    }
  }

  int countDaysExcludingSundays(DateTime start, DateTime end) {
    int count = 0;
    for (int i = 0; i <= end.difference(start).inDays; i++) {
      DateTime current = start.add(Duration(days: i));
      if (current.weekday != DateTime.sunday) {
        count++;
      }
    }
    return count;
  }

  Future<void> _pickFromDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: fromDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        fromDate = picked;
        if (selectedLeaveCreditType == 'Half Day' ||
            selectedLeaveCreditType == 'Short Leave') {
          toDate = picked;
        }
        _calculateTotalDays();
      });
    }
  }

  Future<void> _pickToDate() async {
    if (selectedLeaveCreditType == 'Half Day' ||
        selectedLeaveCreditType == 'Short Leave') {
      return;
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: toDate ?? fromDate ?? DateTime.now(),
      firstDate: fromDate ?? DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        toDate = picked;
        _calculateTotalDays();
      });
    }
  }

  void _submitLWP() {
    if (_formKey.currentState!.validate()) {
      if (fromDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select the Start date')),
        );
        return;
      }
      if (selectedLeaveCreditType == 'Full Day' && toDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select the End date')),
        );
        return;
      }

      double totalDays = double.tryParse(totalDaysController.text) ?? 0.0;
      if (totalDays <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid total days')),
        );
        return;
      }

      context.read<ApplyLWPBloc>().add(ApplyLWP(
        credit_type: selectedLeaveCreditType!,
        start_date: fromDate!.toIso8601String(),
        end_date: (toDate ?? fromDate!).toIso8601String(),
        total_days: totalDays,
        reason: reasonController.text,
        quota_id: 0, // Assigned 0 for LWP
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = screenWidth < 600 ? 16.0 : 24.0;

    return MultiBlocListener(
      listeners: [
        BlocListener<FetchLeaveSettingBloc, ApplyLeaveState>(
          listener: (context, state) {
            if (state is LeaveSettingSuccess) {
              setState(() {
                leaveSetting = state.leaveSetting.toString();
                if (leaveSetting == '1') {
                  if (!leaveCreditTypes.contains('Short Leave')) {
                    leaveCreditTypes.add('Short Leave');
                  }
                }
              });
            }
          },
        ),
        BlocListener<ApplyLWPBloc, ApplyLWPState>(
          listener: (context, state) async {
            if (state is ApplyLWPLoading) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) =>
                const Center(child: CircularProgressIndicator()),
              );
            } else if (state is ApplyLWPSuccess) {
              Navigator.pop(context); // Pop loading
              await showDialog(
                context: context,
                builder: (context) => SuccessDialog(
                  title: 'LWP Applied Successfully',
                  message: 'Your LWP application has been submitted.',
                  buttonText: 'Done',
                  onPressed: () => Navigator.pop(context),
                ),
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => const LeaveStatusScreen()),
              );
            } else if (state is ApplyLWPFailure) {
              Navigator.pop(context); // Pop loading
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(state.errorMessage),
                    backgroundColor: Colors.red),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Apply LWP',
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          leading: IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        bottomNavigationBar: bottomBarIos(),
        drawer: const CustomSidebar(),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Leave credit type',
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedLeaveCreditType,
                    hint: const Text('Select'),
                    items: leaveCreditTypes
                        .map((type) =>
                        DropdownMenuItem(value: type, child: Text(type)))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedLeaveCreditType = val;
                        if (val == 'Half Day' || val == 'Short Leave') {
                          toDate = fromDate;
                        }
                        _calculateTotalDays();
                      });
                    },
                    validator: (val) => val == null ? 'Required' : null,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Start Date',
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  TextFormField(
                    readOnly: true,
                    onTap: _pickFromDate,
                    decoration: InputDecoration(
                      hintText: 'Select Start Date',
                      suffixIcon: const Icon(Icons.calendar_today),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    controller:
                    TextEditingController(text: formatDate(fromDate)),
                  ),
                  const SizedBox(height: 16),
                  const Text('End Date',
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  TextFormField(
                    readOnly: true,
                    onTap: selectedLeaveCreditType == 'Half Day' ||
                        selectedLeaveCreditType == 'Short Leave'
                        ? null
                        : _pickToDate,
                    decoration: InputDecoration(
                      hintText: 'Select End Date',
                      suffixIcon: const Icon(Icons.calendar_today),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      fillColor: selectedLeaveCreditType == 'Half Day' ||
                          selectedLeaveCreditType == 'Short Leave'
                          ? Colors.grey.shade200
                          : null,
                      filled: selectedLeaveCreditType == 'Half Day' ||
                          selectedLeaveCreditType == 'Short Leave',
                    ),
                    controller: TextEditingController(text: formatDate(toDate)),
                  ),
                  const SizedBox(height: 16),
                  const Text('Total Days',
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: totalDaysController,
                    readOnly: true,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      fillColor: Colors.grey.shade100,
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Reason',
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: reasonController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Enter reason',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    validator: (val) =>
                    (val == null || val.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitLWP,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF416CAF),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Apply',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}