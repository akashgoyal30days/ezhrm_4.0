import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'bottombar_ios.dart/bottombar_ios.dart';
import 'constants.dart';
import 'drawer.dart';
import 'services/shared_preferences_singleton.dart';

class LeaveQuota extends StatefulWidget {
  const LeaveQuota({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _LeaveQuotaState createState() => _LeaveQuotaState();
}

class _LeaveQuotaState extends State<LeaveQuota>
    with SingleTickerProviderStateMixin<LeaveQuota> {
  bool visible = false;
  Map? data;
  List? userData;
  String? username;
  String? email;
  String? ppic;
  String? ppic2;
  String? uid;
  String? cid;

  @override
  void initState() {
    super.initState();
    // checkinternetconnection();
    getEmail();
    fetchList();
  }

  var internet = 'yes';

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
      var uri = "$customurl/controller/process/app/leave.php";
      log(uri.toString());
      log({
        'uid': SharedPreferencesInstance.getString('uid'),
        'cid': SharedPreferencesInstance.getString('comp_id'),
        'type': 'fetch_quota'
      }.toString());
      final response = await http.post(Uri.parse(uri), body: {
        'uid': SharedPreferencesInstance.getString('uid'),
        'cid': SharedPreferencesInstance.getString('comp_id'),
        'type': 'fetch_quota'
      }, headers: <String, String>{
        'Accept': 'application/json',
      });
      data = json.decode(response.body);
      log(data.toString());

      setState(() {
        visible = true;
        userData = data!["data"];

        visible = true;
      });
      if (debug == 'yes') {
        //printLog(userData.toString());
      }
      // ignore: empty_catches
    } catch (error) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const bottombar_ios(),
      drawer:
          const CustomDrawer(currentScreen: AvailableDrawerScreens.leaveQuota),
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
        bottomOpacity: 0,
        elevation: 0,
        title: const Text(
          "Leave Quota",
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: Colors.white,
      body: userData == null
          ? Center(
              child: LoadingAnimationWidget.flickr(
                leftDotColor: Colors.indigo,
                rightDotColor: Colors.blue,
                size: 60,
              ),
            )
          : userData!.isEmpty || userData == null
              ? const Center(
                  child: Text(
                    'No leave quota assigned',
                    style: TextStyle(
                        fontFamily: font1,
                        fontSize: 22,
                        fontWeight: FontWeight.w400,
                        color: Colors.black),
                  ),
                )
              : ListView.builder(
                  itemCount: userData == null ? 0 : userData!.length,
                  itemBuilder: (BuildContext context, int index) {
                    return Card(
                      elevation: 5,
                      margin: const EdgeInsets.all(18.0),
                      child: Column(
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(0)),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.blue, Colors.indigo],
                              ),
                            ),
                            width: MediaQuery.of(context).size.width,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Padding(
                                  padding: const EdgeInsets.all(3.0),
                                  child: Text(
                                    userData![index]["type"],
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 20),
                                  )),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Spacer(),
                              SizedBox(
                                // width: MediaQuery.of(context).size.width,
                                width: 150,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    children: [
                                      const Card(
                                          elevation: 0,
                                          child: Center(
                                              child: Text(
                                            'Total',
                                            style: TextStyle(
                                              color: Color(0xff072a99),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 20,
                                            ),
                                          ))),
                                      Center(
                                          child: Text(
                                        userData![index]["total_quota"],
                                        style: const TextStyle(
                                            fontFamily: font1,
                                            color: Colors.black,
                                            fontSize: 20),
                                      )),
                                    ],
                                  ),
                                ),
                              ),
                              const Spacer(),
                              SizedBox(
                                // width: MediaQuery.of(context).size.width,
                                width: 150,
                                child: Column(
                                  children: [
                                    const Card(
                                        elevation: 0,
                                        child: Center(
                                            child: Text(
                                          'Available',
                                          style: TextStyle(
                                              fontFamily: font1,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xff072a99),
                                              fontSize: 20),
                                        ))),
                                    Center(
                                        child: Text(
                                      userData![index]["avail_quota"],
                                      style: const TextStyle(
                                          fontFamily: font1,
                                          color: Colors.black,
                                          fontSize: 20),
                                    )),
                                  ],
                                ),
                              ),
                              const Spacer(),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Spacer(),
                              SizedBox(
                                // width: MediaQuery.of(context).size.width,
                                width: 150,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    children: [
                                      const Card(
                                          elevation: 0,
                                          child: Center(
                                              child: Text(
                                            'Availed',
                                            style: TextStyle(
                                              color: Color(0xff072a99),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 20,
                                            ),
                                          ))),
                                      Center(
                                          child: Text(
                                        userData![index]["availed"].toString(),
                                        style: const TextStyle(
                                            fontFamily: font1,
                                            color: Colors.black,
                                            fontSize: 20),
                                      )),
                                    ],
                                  ),
                                ),
                              ),
                              const Spacer(),
                              SizedBox(
                                // width: MediaQuery.of(context).size.width,
                                width: 150,
                                child: Column(
                                  children: [
                                    const Card(
                                        elevation: 0,
                                        child: Center(
                                            child: Text(
                                          'Lapsed',
                                          style: TextStyle(
                                              fontFamily: font1,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xff072a99),
                                              fontSize: 20),
                                        ))),
                                    Center(
                                        child: Text(
                                      userData![index]["lapsed"].toString(),
                                      style: const TextStyle(
                                          fontFamily: font1,
                                          color: Colors.black,
                                          fontSize: 20),
                                    )),
                                  ],
                                ),
                              ),
                              const Spacer(),
                            ],
                          )
                        ],
                      ),
                    );
                  }),
      /* floatingActionButton: GestureDetector(
        child: FloatingActionButton(
        backgroundColor: Colors.indigo,
         onPressed: () {
           logOut(context);
        },child:  Icon(Icons.directions_run,),
          elevation: 40,
          hoverColor: Colors.red,
          splashColor: Colors.red,
          focusElevation: 200,
    ),
     onLongPress: (){

     },

      ),*/
      //bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }
}
