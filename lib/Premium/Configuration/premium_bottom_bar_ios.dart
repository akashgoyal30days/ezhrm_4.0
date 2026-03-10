import 'dart:io';

import 'package:flutter/material.dart';

import '../Authentication/User_Information/user_details.dart';
import '../Authentication/User_Information/user_session.dart';
import '../Dependency_Injection/dependency_injection.dart';
import '../dashboard/location_service.dart';
import '../dashboard/screen/dashboard.dart';
import 'ApiUrlConfig.dart';

// ignore: camel_case_types
class bottomBarIos extends StatefulWidget {
  const bottomBarIos({super.key});

  @override
  State<bottomBarIos> createState() => _bottomBarIosState();
}
// ignore: camel_case_types

class _bottomBarIosState extends State<bottomBarIos> {
  final userSession = getIt<UserSession>();
  final userDetails = getIt<UserDetails>();
  final apiUrlConfig = getIt<ApiUrlConfig>();
  final locationService = getIt<LocationService>();
  @override
  void initState() {
    super.initState();
  }

  opendrawer() {
    Scaffold.of(context).openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return Platform.isIOS
        ? Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(0),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.indigo,
                  Colors.blue.shade600,
                ],
              ),
              // gradient: const LinearGradient(
              //   begin: Alignment.topCenter,
              //   end: Alignment.bottomCenter,
              //   colors: [
              //     Colors.black,
              //     Colors.indigo,
              //   ],
              // ),
            ),
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Scaffold.of(context).openDrawer();
                  },
                  child: const Icon(
                    Icons.menu,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(
                  width: 55,
                ),
                GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: ((context) => HomeScreen(
                                  userSession: userSession,
                                  userDetails: userDetails,
                                  apiUrlConfig: apiUrlConfig,
                                  locationService: locationService))));
                    },
                    child: const Icon(
                      Icons.home,
                      color: Colors.white,
                    )),
                const SizedBox(
                  width: 55,
                ),
                GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                    )),
              ],
            ),
          )
        : const SizedBox();
  }
}
