import '../utils/logger.dart';
import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;

import 'constants.dart';

Future loginUser(String email, String password, String did, String appversion,
    String ftoken) async {
  var uri = "$customurl/controller/process/app/login.php";
  final response = await http.post(Uri.parse(uri), body: {
    // ignore: dead_null_aware_expression
    'email': email ?? "",
    // ignore: dead_null_aware_expression
    'password': password ?? "",
    // ignore: dead_null_aware_expression
    'device_id': did ?? "",
    'device_id2': did ?? "",
    'version': appversion ?? "",
    'firebase': ftoken ?? "",
    'platform': 'android',
  }, headers: <String, String>{
    'Accept': 'application/json',
    // ignore: dead_null_aware_expression
  });
  // ignore: dead_null_aware_expression

  // ignore: dead_null_aware_expression
  log({
    'email': email ?? "",
    'password': password ?? "",
    'device_id': did ?? "",
    'device_id2': did ?? "",
    'version': appversion ?? "",
    'firebase': ftoken ?? "",
    'platform': 'android',
  }.toString());
  return json.decode(response.body);
}

Future fetchQuots(String uuid, String ccid) async {
  var uri = "$customurl/controller/process/app/leave.php";
  final response = await http.post(Uri.parse(uri), body: {
    'uid': uuid,
    'cid': ccid,
    'type': 'fetch_quota'
  }, headers: <String, String>{
    'Accept': 'application/json',
  });
  return json.decode(response.body);
}

Future googleLoginUser(
    String email, String did, String ftoken, String version) async {
  var uri = "$customurl/controller/process/app/user_glogin.php";
  final response = await http.post(Uri.parse(uri), body: {
    'type': 'glogin',
    'email': email,
    'device_id': did,
    'device_id2': did,
    'version': version,
    'platform': 'android',
    'firebase': ftoken,
  }, headers: <String, String>{
    'Accept': 'application/json',
  });
  printLog(
      'request body for the google sign in email : $email, did : $did, ftoken : $ftoken');
  return json.decode(response.body);
}
