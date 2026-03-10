import '../utils/logger.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'bottombar_ios.dart/bottombar_ios.dart';
import 'constants.dart';
import 'drawer.dart';
import 'services/shared_preferences_singleton.dart';

class MyHoliday extends StatefulWidget {
  const MyHoliday({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MyHolidayState createState() => _MyHolidayState();
}

class _MyHolidayState extends State<MyHoliday>
    with SingleTickerProviderStateMixin<MyHoliday> {
  bool visible = false;
  Map? data;
  Map? datanew;
  List? userData;
  List? userDatanew;
  String? username;
  String? email;
  String? ppic;
  String? ppic2;
  String? uid;
  String? cid;
  var currDt = DateTime.now();

  var internet = 'yes';

  @override
  void initState() {
    super.initState();
    // checkinternetconnection();
    getEmail();
    fetchList();
  }

  Future getEmail() async {
    setState(() {
      email = SharedPreferencesInstance.getString('email');
      username = SharedPreferencesInstance.getString('username');
      ppic = SharedPreferencesInstance.getString('profile');
      ppic2 = SharedPreferencesInstance.getString('profile2');
      uid = SharedPreferencesInstance.getString('uid');
      cid = SharedPreferencesInstance.getString('comp_id');
    });
  }

  Future fetchList() async {
    try {
      var uri = "$customurl/controller/process/app/attendance.php";
      final response = await http.post(Uri.parse(uri), body: {
        'type': 'fetch_holiday',
        'cid': SharedPreferencesInstance.getString('comp_id'),
        'uid': SharedPreferencesInstance.getString('uid'),
        'year': currDt.year.toString()
      }, headers: <String, String>{
        'Accept': 'application/json',
      });
      data = json.decode(response.body);
      setState(() {
        visible = true;
        userData = data!["data"];
        printLog(userData);
        //da = data["data"]["status"];
        visible = true;
      });
      if (debug == 'yes') {
        //printLog(userData.toString());
      }
      // ignore: empty_catches
    } catch (error) {}
  }

  // String username = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const bottombar_ios(),
      drawer:
          const CustomDrawer(currentScreen: AvailableDrawerScreens.holidayList),

      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0.0,
        backgroundColor: Colors.blue,
        title: const Text(
          'Holiday List',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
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
              child: userData!.isEmpty
                  ? const Center(
                      child: Text(
                        'No Holidays Available',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w400,
                            color: Colors.black),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: userData == null ? 0 : userData!.length,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${userData![index]['remarks']}',
                                    style: const TextStyle(
                                        fontFamily: font1,
                                        color: Color(0xff072a99),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20),
                                  ),
                                  Text(
                                    DateFormat('d MMM, y').format(
                                      DateTime(
                                          int.parse(userData![index]['date']
                                              .toString()
                                              .substring(0, 4)),
                                          int.parse(userData![index]['date']
                                              .toString()
                                              .substring(5, 7)),
                                          int.parse(userData![index]['date']
                                              .toString()
                                              .substring(8))),
                                    ),
                                    style: const TextStyle(
                                        fontFamily: font1,
                                        fontStyle: FontStyle.italic),
                                  ),
                                ],
                              ),
                              const Divider(),
                            ],
                          ),
                        );
                      }),
            ),
      //bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }
}
