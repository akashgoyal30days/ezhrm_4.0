import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'bottombar_ios.dart/bottombar_ios.dart';
import 'constants.dart';
import 'drawer.dart';
import 'services/shared_preferences_singleton.dart';

class WorkReporting extends StatefulWidget {
  const WorkReporting({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _WorkReportingState createState() => _WorkReportingState();
}

class _WorkReportingState extends State<WorkReporting>
    with SingleTickerProviderStateMixin<WorkReporting> {
  bool visible = false;
  Map? data;
  Map? datanew;
  Map? userData;
  List? userDatanew;
  // ignore: unused_field
  String? _mylist;
  // ignore: unused_field
  String? _mycredit;
  String? username;
  String? email;
  String? ppic;
  String? ppic2;
  String? uid;
  String? cid;
  String? todaysplan;
  String? todayscompletedwork;
  String? nextdayplaning;
  TextEditingController todaycompleteworkcontroller = TextEditingController();
  TextEditingController nextdayplaningcontroller = TextEditingController();
  // ignore: non_constant_identifier_names

  bool istodaycompletedwork_readonly = true;
  bool isnextdayplaning_readonly = true;

  dynamic newdata;
  var internet = 'yes';

  @override
  void initState() {
    super.initState();
    fetch_today_workreport();
  }

  showLoaderDialogwithName(BuildContext context, String message) {
    AlertDialog alert = AlertDialog(
      contentPadding: const EdgeInsets.all(15),
      content: Row(
        children: [
          const CircularProgressIndicator(color: themecolor),
          Container(
              margin: const EdgeInsets.only(left: 25),
              child: Text(
                message,
                style: const TextStyle(
                    fontWeight: FontWeight.w500, color: themecolor),
              )),
        ],
      ),
    );
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
    // ignore: non_constant_identifier_names
  }

  Future fetch_today_workreport() async {
    try {
      var uri = "$customurl/controller/process/app/user_task.php";
      final response = await http.post(Uri.parse(uri), body: {
        'uid': SharedPreferencesInstance.getString('uid'),
        'cid': SharedPreferencesInstance.getString('comp_id'),
        'type': 'work_report'
      }, headers: <String, String>{
        'Accept': 'application/json',
      });
      var rsp = jsonDecode(response.body);
      log("Work Reporting Data : $rsp");
      if (rsp.containsKey("status")) {
        if (rsp["status"].toString() == "true") {
          userData = rsp;
          todayscompletedwork = userData!["today_work"];
          nextdayplaning = userData!["tomorrow_plan"];
          todaysplan = userData!["today_plan"];

          todaycompleteworkcontroller.text = todayscompletedwork!;
          nextdayplaningcontroller.text = nextdayplaning!;

          setState(() {});
        } else {
          userData = {};
          setState(() {});
        }
      }
    } catch (error) {
      log(error.toString());
      // ignore: non_constant_identifier_names
    }
  }

  Future submit_work() async {
    try {
      var uri = "$customurl/controller/process/app/user_task.php";
      final response = await http.post(Uri.parse(uri), body: {
        'uid': SharedPreferencesInstance.getString('uid'),
        'cid': SharedPreferencesInstance.getString('comp_id'),
        'type': 'add_work',
        "work": todaycompleteworkcontroller.text,
        "plan": nextdayplaningcontroller.text,
      }, headers: <String, String>{
        'Accept': 'application/json',
      });
      var rsp = jsonDecode(response.body);
      log(rsp.toString());
      // ignore: use_build_context_synchronously
      if (rsp.containsKey("status")) {
        if (rsp["status"].toString() == "true") {
          Navigator.pop(context);
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (context) => const WorkReporting()));
        }
      }
    } catch (error) {
      log(error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const bottombar_ios(),
      drawer: const CustomDrawer(
          currentScreen: AvailableDrawerScreens.WorkReporting),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.indigo,
                Colors.blue.shade600,
              ],
            ),
          ),
        ),
        elevation: 0,
        title: const Text(
          "Work Reporting",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),
      body: userData == null
          ? Center(
              child: LoadingAnimationWidget.flickr(
                leftDotColor: Colors.indigo,
                rightDotColor: Colors.blue,
                size: 60,
              ),
            )
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Colors.white],
                ),
              ),
              child: ListView(
                children: [
                  const SizedBox(
                    height: 5,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(
                        top: 10, bottom: 10, left: 20, right: 20),
                    child: Text(
                      "Todays Plan Work",
                      style: TextStyle(
                          color: themecolor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: TextField(
                      readOnly: true,
                      decoration: InputDecoration(
                          hintText: todaysplan ?? "",
                          border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.blue.shade50),
                      minLines: 12,
                      maxLines: 15,
                    ),
                  ),
                  const Divider(
                    thickness: 10,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Today Completed Work",
                          style: TextStyle(
                              color: themecolor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        MaterialButton(
                          textColor: Colors.white,
                          color: Colors.blue,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                          },
                          child: const Text("Sumbit"),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: TextField(
                      controller: todaycompleteworkcontroller,
                      decoration: InputDecoration(
                          hintText: todayscompletedwork ?? "",
                          border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.grey.shade200),
                      minLines: 12,
                      maxLines: 15,
                    ),
                  ),
                  const Divider(
                    thickness: 10,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Next Day Planning",
                          style: TextStyle(
                              color: themecolor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        MaterialButton(
                          textColor: Colors.white,
                          color: Colors.blue,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                          },
                          child: const Text("Sumbit"),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: TextField(
                      controller: nextdayplaningcontroller,
                      decoration: InputDecoration(
                          hintText: nextdayplaning ?? "",
                          border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.grey.shade200),
                      minLines: 12,
                      maxLines: 15,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: MaterialButton(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                        color: themecolor,
                        child: const Text(
                          "Submit",
                          style: TextStyle(color: Colors.white),
                        ),
                        onPressed: () {
                          submit_work();
                          showLoaderDialogwithName(context, "please wait..");
                        }),
                  )
                ],
              ),
            ),
    );
  }
}
