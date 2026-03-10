import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:minimize_flutter_app/minimize_flutter_app.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:safe_device/safe_device.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../standard_app_entry.dart';
import 'home_bottom_navigation_bar.dart';
import 'login.dart';
import 'services/shared_preferences_singleton.dart';

class StandardSplashScreen extends StatefulWidget {
  const StandardSplashScreen({super.key});

  @override
  State<StandardSplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<StandardSplashScreen> {
  @override
  void initState() {
    super.initState();
    checkdevicerooted();
  }

  String? appsign;
  checkdevicerooted() async {
    if (kReleaseMode) {
      bool isRooted;
      try {
        isRooted = await SafeDevice.isJailBroken;
      } on PlatformException {
        isRooted = false;
      }

      if (isRooted == true) {
        Fluttertoast.showToast(
            msg: "Device is Rooted, You Can't Use this Application",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            timeInSecForIosWeb: 2,
            backgroundColor: Colors.white,
            textColor: Colors.black,
            fontSize: 16.0);
      } else {
        movetonextscreen();
        // appsign = await verifyAppSignature();
        // setState(() {});
        // if (appsign == "cedf08356571bfa935778c183440b9048ca51dd4") {
        //   movetonextscreen();
        // } else {
        //   Fluttertoast.showToast(
        //       msg: "This App has been tampered With, app will not run",
        //       toastLength: Toast.LENGTH_SHORT,
        //       gravity: ToastGravity.BOTTOM,
        //       timeInSecForIosWeb: 2,
        //       backgroundColor: Colors.white,
        //       textColor: Colors.black,
        //       fontSize: 16.0);
        // }
      }
    } else {
      movetonextscreen();
    }
  }

  noInternetConnectiondailog() {
    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) => PopScope(
              canPop: false,
              child: AlertDialog(
                titlePadding: const EdgeInsets.only(
                    left: 15, right: 15, top: 15, bottom: 10),
                contentPadding: const EdgeInsets.only(
                    left: 15, right: 15, top: 10, bottom: 10),
                actionsAlignment: MainAxisAlignment.end,
                actions: [
                  TextButton(
                      onPressed: () async {
                        if (Platform.isAndroid) {
                          await MinimizeFlutterApp.minimizeApp();
                        } else {
                          await MinimizeFlutterApp.minimizeApp();
                        }
                      },
                      child: const Text(" Close "))
                ],
                title: const Text(
                  "No Internet Connection",
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w500),
                ),
                content: const Text(
                  "Please check your connection status and try again.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w300),
                ),
              ),
            ));
  }

  String? savedusername;
  getusername() async {
    SharedPreferences usernameavailable = await SharedPreferences.getInstance();
    savedusername = usernameavailable.getString("username").toString();
    log("Username : ${savedusername!}");
  }

  movetonextscreen() async {
    getusername();
    await initializeApp();

    final prefs = await SharedPreferences.getInstance();
    final isSocialLogin = prefs.getBool('is_social_login') ?? false;

    // Clear the one-time flag if it was set
    if (isSocialLogin) {
      await prefs.setBool('is_social_login', false);
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SharedPreferencesInstance.isUserLoggedIn
              ? const HomeBottomNavigationBar()
              : Login(isAutoGoogleLogin: isSocialLogin),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext contxt) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.indigo,
              Colors.blue.shade600,
            ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: SizedBox.expand(
              child: Column(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Image.asset(
                          "assets/ezlogo.png",
                          scale: 4,
                        ),
                        LoadingAnimationWidget.fourRotatingDots(
                          color: Colors.white54,
                          size: 50,
                        )
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: FutureBuilder<PackageInfo>(
                        future: PackageInfo.fromPlatform(),
                        builder: ((contet, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.done) {
                            return Text(
                              snapshot.data!.version,
                              style: const TextStyle(color: Colors.white54),
                            );
                          }
                          // Place Holder Transparent Text
                          return const Text(
                            "0.0.0",
                            style: TextStyle(color: Colors.transparent),
                          );
                        })),
                  )
                ],
              ),
            ),
          ),
        ),
      );
}
