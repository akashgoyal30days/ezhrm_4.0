import '../utils/logger.dart';
import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;

import 'constants.dart';
import 'editprofile.dart';
import 'services/shared_preferences_singleton.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({
    super.key,
    this.openDrawer,
  });
  final VoidCallback? openDrawer;

  @override
  // ignore: library_private_types_in_public_api
  _UserProfileState createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  bool showLoadingSpinner = true, showError = false;

  @override
  void initState() {
    super.initState();
    fetchUserProfileDetails();
  }

  Future fetchUserProfileDetails([bool refresh = false]) async {
    printLog('🔄 fetchUserProfileDetails called | refresh = $refresh');

    // final isUserDataSaved =
    //     SharedPreferencesInstance.instance!.getBool("userDataSaved") ?? false;
    //
    // printLog('💾 userDataSaved flag = $isUserDataSaved');
    //
    // if (!refresh && isUserDataSaved) {
    //   printLog('✅ Using cached user profile data');
    //   setState(() {
    //     showLoadingSpinner = false;
    //   });
    //   return;
    // }

    try {
      final uri = "$customurl/controller/process/app/profile.php";
      final cid = SharedPreferencesInstance.getString('comp_id') ?? "";
      final uid = SharedPreferencesInstance.getString('uid') ?? "";

      printLog('🌐 API URL → $uri');
      printLog('📤 Request Params → type=fetch_profile, cid=$cid, uid=$uid');

      final response = await http.post(
        Uri.parse(uri),
        body: {
          'type': 'fetch_profile',
          'cid': cid,
          'uid': uid,
        },
        headers: {
          'Accept': 'application/json',
        },
      );

      printLog('📥 Response Status Code → ${response.statusCode}');
      printLog('📥 Raw Response Body → ${response.body}');

      final data = json.decode(response.body);
      printLog('📦 Decoded JSON → $data');

      final List userData = data["data"];
      printLog('👤 User Data Extracted → ${userData[0]}');

      await SharedPreferencesInstance.saveUserProfileData(userData[0]);
      printLog('✅ User profile saved to SharedPreferences');

      setState(() {
        showLoadingSpinner = false;
      });

      printLog('🏁 fetchUserProfileDetails completed successfully');
      return;
    } catch (error, stackTrace) {
      printLog('❌ Error in fetchUserProfileDetails');
      printLog('❌ Error → $error');
      printLog('🧵 StackTrace → $stackTrace');
    }

    setState(() {
      showError = true;
    });

    Fluttertoast.showToast(
      msg: "Problem Fetching Details",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 2,
      backgroundColor: Colors.white,
      textColor: Colors.black,
      fontSize: 16.0,
    );

    printLog('⚠️ Error UI shown to user');
  }

  @override
  Widget build(BuildContext context) {
    String userImageUrl = SharedPreferencesInstance.getString("Myimg");
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: widget.openDrawer,
        ),
        backgroundColor: Colors.blue,
        elevation: 0,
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
        title: const Text(
          'Employee Profile',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            color: Colors.white,
            splashColor: Colors.blue,
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const EditProfile())),
          ),
        ],
      ),
      body: showLoadingSpinner
          ? const Center(
              child: SpinKitFadingFour(color: Color(0xff072a99)),
            )
          : ListView(
              padding: const EdgeInsets.all(5),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(5, 10, 5, 0),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    elevation: 20,
                    child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.blue,
                            Colors.indigo,
                          ],
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          const SizedBox(height: 10),
                          userImageUrl != ""
                              ? GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      barrierColor: Colors.black87,
                                      barrierDismissible: true,
                                      builder: (_) => Dialog(
                                        elevation: 0,
                                        insetPadding: EdgeInsets.zero,
                                        backgroundColor: Colors.transparent,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InteractiveViewer(
                                              child: Padding(
                                                  padding: const EdgeInsets.all(
                                                      15.0),
                                                  child: CachedNetworkImage(
                                                    imageUrl: userImageUrl,
                                                  )),
                                            ),
                                            TextButton(
                                                onPressed: () async {
                                                  Navigator.pop(context);
                                                  fetchUserProfileDetails(
                                                      await Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          const EditProfile(),
                                                    ),
                                                  ));
                                                },
                                                child:
                                                    const Text("Edit Image")),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                  child: SizedBox(
                                      height: 100,
                                      width: 100,
                                      child: Container(
                                        decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white),
                                        padding: const EdgeInsets.all(2),
                                        child: ClipOval(
                                            child: CachedNetworkImage(
                                          imageUrl: userImageUrl,
                                          fit: BoxFit.cover,
                                        )),
                                      )))
                              : GestureDetector(
                                  onTap: () async => fetchUserProfileDetails(
                                      await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const EditProfile(),
                                    ),
                                  )),
                                  child: Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.0,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.add_a_photo,
                                      color: Color(0xff072a99),
                                    ),
                                  ),
                                ),
                          const SizedBox(height: 8),
                          Text(
                            SharedPreferencesInstance.getString("Myname") ?? "",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            SharedPreferencesInstance.getString("Mydesig") ??
                                "",
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            SharedPreferencesInstance.getString("Myemail") ??
                                "",
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _ProfileDataItem(
                  icon: const Icon(Icons.av_timer),
                  title: "Office Timing",
                  data: (SharedPreferencesInstance.getString("shiftstart") ??
                          "") +
                      " to " +
                      (SharedPreferencesInstance.getString("shiftend") ?? ""),
                ),
                _ProfileDataItem(
                  icon: const Icon(Icons.badge),
                  title: "Employee ID",
                  data: SharedPreferencesInstance.getString("Myid") ?? "",
                ),
                _ProfileDataItem(
                  icon: const Icon(Icons.phone),
                  title: "Phone Number",
                  data: SharedPreferencesInstance.getString("Myphone") ?? "",
                ),
                _ProfileDataItem(
                  icon: const Icon(Icons.flag),
                  title: "Reporting To",
                  data:
                      SharedPreferencesInstance.getString("Myreporting") ?? "",
                ),
                _ProfileDataItem(
                  icon: const Icon(Icons.work),
                  title: "Date Of Joining",
                  data: SharedPreferencesInstance.getString("Mydoj") ?? "",
                ),
                _ProfileDataItem(
                  icon: const Icon(Icons.cake),
                  title: "Date Of Birth",
                  data: SharedPreferencesInstance.getString("Mydob") ?? "",
                  addDivider: false,
                ),
                const SizedBox(height: 30),
                // TextButton(
                //   onPressed: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(
                //         builder: (context) => const ChangePasswordScreen(),
                //       ),
                //     );
                //   },
                //   style: ButtonStyle(
                //       foregroundColor:
                //           MaterialStateProperty.all(const Color(0xff072a99))),
                //   child: const Text("Change Password"),
                // ),
                // TextButton.icon(
                //     icon: const Icon(Icons.logout),
                //     onPressed: () {
                //       GoogleSignIn().disconnect();
                //       SharedPreferencesInstance.logOut();
                //       Navigator.pushReplacement(
                //         context,
                //         MaterialPageRoute(
                //           builder: (context) => const Login(),
                //         ),
                //       );
                //     },
                //     label: const Text("Log Out"),
                //     style: ButtonStyle(
                //         padding: MaterialStateProperty.all(EdgeInsets.zero),
                //         foregroundColor: MaterialStateProperty.all(
                //           Colors.red,
                //         ))),
                const SizedBox(height: 10),
              ],
            ),
    );
  }
}

class _ProfileDataItem extends StatelessWidget {
  const _ProfileDataItem({
    @required this.title,
    @required this.data,
    @required this.icon,
    this.addDivider = true,
  });

  final String? title, data;
  final bool? addDivider;
  final Icon? icon;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: icon,
              ),
              Expanded(
                child: Text(
                  title!,
                  style: TextStyle(color: Colors.grey[700], fontSize: 16),
                ),
              ),
              Expanded(
                  child: Text(
                data!,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              )),
            ],
          ),
          const SizedBox(height: 8),
          if (addDivider!) const Divider(),
        ],
      ),
    );
  }
}
