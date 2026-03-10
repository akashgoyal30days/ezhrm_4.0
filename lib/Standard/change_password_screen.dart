import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'bottombar_ios.dart/bottombar_ios.dart';
import 'constants.dart';
import 'custom_text_field.dart';
import 'drawer.dart';
import 'login.dart';
import 'services/shared_preferences_singleton.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ChangePasswordScreenState createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen>
    with SingleTickerProviderStateMixin<ChangePasswordScreen> {
  final cpassController = TextEditingController();
  final newpassController = TextEditingController();
  final cnfNewpassController = TextEditingController();
  dynamic data;
  List? userData;
  String? name;
  String? email;
  String? avatar;

  var internet = 'yes';

  @override
  void initState() {
    super.initState();
    // checkinternetconnection();
    getEmails();
  }

  String btnstate = '';

  load() {
    if (btnstate == 'hide') {
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            titlePadding: const EdgeInsets.fromLTRB(0, 2, 0, 0),
            backgroundColor: Colors.transparent,
            elevation: 80,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10.0))),
            title: Center(
                child: Column(
              children: [
                Center(
                  child: LoadingAnimationWidget.flickr(
                    leftDotColor: Colors.indigo,
                    rightDotColor: Colors.blue,
                    size: 60,
                  ),
                )
              ],
            )),
          );
        },
      );
    }
  }

  Future getEmails() async {
    setState(() {
      email = SharedPreferencesInstance.getString('email');
      name = SharedPreferencesInstance.getString('username');
      avatar = SharedPreferencesInstance.getString('profile');
    });
    if (debug == 'yes') {
      //printLog(name);
      //printLog(email);
    }
  }

  Future cpass() async {
    cnfNewpassController.clear();
    try {
      var uri = "$customurl/controller/process/app/extras.php";
      final response = await http.post(Uri.parse(uri), body: {
        'uid': SharedPreferencesInstance.getString('uid'),
        'cid': SharedPreferencesInstance.getString('comp_id'),
        'new_pwd': newpassController.text,
        'c_pwd': cpassController.text,
        'type': 'change_password'
      }, headers: <String, String>{
        'Accept': 'application/json',
      });
      data = json.decode(response.body);
      userData = data["data"];
      if (data['status'] == true) {
        cpassController.clear();
        newpassController.clear();
        SharedPreferencesInstance.logOut();
        // ignore: use_build_context_synchronously
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const Login(),
          ),
        );
        Fluttertoast.showToast(
            msg: "Password Changed Successfully, Relogin",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
            timeInSecForIosWeb: 20000,
            backgroundColor: Colors.black,
            textColor: Colors.white,
            fontSize: 16.0);
      } else if (data['status'] == false) {
        Fluttertoast.showToast(
            msg: data['msg'],
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
            timeInSecForIosWeb: 20000,
            backgroundColor: Colors.black,
            textColor: Colors.white,
            fontSize: 16.0);
      }
      if (debug == 'yes') {
        //printLog(data.toString());
        // ignore: use_build_context_synchronously
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
          "Something went wrong, please retry",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
        ),
        duration: Duration(seconds: 1),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const bottombar_ios(),
      drawer: CustomDrawer(
        currentScreen: AvailableDrawerScreens.changePassword,
      ),
      appBar: AppBar(
        title: const Text(
          'Change Password',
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                hint: "Current Password",
                controller: cpassController,
                isPassword: true,
                textInputType: TextInputType.visiblePassword,
              ),
              CustomTextField(
                hint: "New Password",
                controller: newpassController,
                isPassword: true,
                textInputType: TextInputType.visiblePassword,
              ),
              CustomTextField(
                hint: "Confirm New Password",
                controller: cnfNewpassController,
                isPassword: true,
                textInputType: TextInputType.visiblePassword,
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  onPressed: () {
                    if (newpassController.text.isEmpty ||
                        newpassController.text.isEmpty ||
                        cpassController.text.isEmpty) {
                      return;
                    }
                    if (newpassController.text == cnfNewpassController.text &&
                        newpassController.text != cpassController.text) {
                      cpass();
                    } else if (newpassController.text !=
                        cnfNewpassController.text) {
                      Fluttertoast.showToast(
                          msg:
                              "Confirm Password And New Password Doesn't Matched",
                          toastLength: Toast.LENGTH_SHORT,
                          gravity: ToastGravity.CENTER,
                          timeInSecForIosWeb: 20000,
                          backgroundColor: Colors.black,
                          textColor: Colors.white,
                          fontSize: 16.0);
                    } else if (newpassController.text == cpassController.text) {
                      Fluttertoast.showToast(
                          msg:
                              "New Password And Current Password Should Not Be Same",
                          toastLength: Toast.LENGTH_SHORT,
                          gravity: ToastGravity.CENTER,
                          timeInSecForIosWeb: 20000,
                          backgroundColor: Colors.black,
                          textColor: Colors.white,
                          fontSize: 16.0);
                    }
                    setState(() {});
                  },
                  style: ButtonStyle(
                    padding: WidgetStateProperty.all(const EdgeInsets.all(15)),
                    shape: WidgetStateProperty.all(RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
                    backgroundColor: WidgetStateProperty.all(
                      const Color(0xff072a99),
                    ),
                    elevation: WidgetStateProperty.all(8),
                  ),
                  child: const Text("Change Password"),
                ),
              ),
            ],
          ),
        ),
      ),
      // bottomNavigationBar: CustomBottomNavigationBar(),
    );
  }
}
