import '../utils/logger.dart';
import 'package:http/http.dart';

import '../standard_app_entry.dart';
import 'constants.dart';
import 'services/shared_preferences_singleton.dart';

class ErrorAPI {
  static errorOccuredAPI(String error, {String? url, String? body}) {
    printLog(
        "user name: ${SharedPreferencesInstance.getString("Myname")} company name: ${goGreenModel!.companyName} error: $error url:$url body:$body");
    post(Uri.parse("$customurl/controller/process/app/extras.php"), body: {
      "type": "log_error",
      "error":
          "user name: ${SharedPreferencesInstance.getString("Myname")} company name: ${goGreenModel!.companyName} error: $error url:$url body:$body"
    });
  }
}
