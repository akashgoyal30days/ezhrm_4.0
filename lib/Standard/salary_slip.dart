import '../utils/logger.dart';
import 'dart:convert';
import 'dart:core';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html_to_pdf_plus/flutter_html_to_pdf_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter_plus/webview_flutter_plus.dart';
import 'bottombar_ios.dart/bottombar_ios.dart';
import 'constants.dart';
import 'package:path_provider/path_provider.dart';

import 'drawer.dart';
import 'utils/downloads_path_provider.dart';

const kHtml = """
<h1>Heading</h1>
<p>A paragraph with <strong>strong</strong> <em>emphasized</em> text.</p>
<ol>
  <li>List item number one</li>
  <li>
    Two
    <ul>
      <li>2.1 (nested)</li>
      <li>2.2</li>
    </ul>
  </li>
  <li>Three</li>
</ol>
<p>And YouTube video!</p>
<iframe src="https://www.youtube.com/embed/jNQXAC9IVRw" width="560" height="315"></iframe>
""";

class SalarySlip extends StatefulWidget {
  const SalarySlip({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SalarySlipState createState() => _SalarySlipState();
}

class _SalarySlipState extends State<SalarySlip>
    with SingleTickerProviderStateMixin<SalarySlip> {
  bool visible = false;
  String? generatedPdfFilePath;
  //final pdf = Document();
  var currDt = DateTime.now();
  Map? data;
  Map? datanew;
  dynamic userData;
  dynamic userDatanew;
  dynamic cdetails;
  dynamic accdetails;
  List? earnings;
  dynamic concatenate;
  List<dynamic>? newListlabel;
  List<dynamic>? newListamount;
  List<dynamic>? deductionlabel;
  List<dynamic>? deductionamount;
  List? deductions;
  dynamic workeddays;
  dynamic leave;
  dynamic paiddays;
  dynamic notpayable;
  dynamic tovrt;
  String? username;
  String? htmldata;
  String? email;
  String? ppic;
  String? ppic2;
  String? uid;
  String? cid;
  dynamic name;
  dynamic fathername;
  dynamic sundayandholiday;
  dynamic aadhar;
  dynamic desig;
  dynamic eid;
  List<dynamic>? list;
  dynamic compname;
  String? compadd;
  dynamic compdist;
  dynamic compstate;
  dynamic comppincode;
  dynamic complogo;
  dynamic tearnings;
  dynamic tdeduct;
  dynamic elist;
  String? val;
  dynamic listlabel;
  var listamount = [];
  dynamic netsalary;
  dynamic reimbursement;
  dynamic loanadj;
  dynamic salaryadv;
  dynamic adjustment;
  dynamic advancesalary;
  dynamic loandeducted;
  dynamic loantaken;
  dynamic loanoutstanding;
  dynamic loanpaid;
  dynamic bname;
  dynamic accno;
  dynamic panno;
  dynamic esino;
  dynamic pfno;
  dynamic year;
  dynamic month;
  String? screen;
  dynamic newdata;
  dynamic i;
  dynamic y;
  dynamic myearninglist;
  dynamic myearningamount;
  dynamic htmlContent;
  Future<Directory?> downloadsDirectory =
      DownloadsPathProvider.downloadsDirectory;

  Future<Directory?> _getDownloadDirectory() async {
    if (Platform.isAndroid) {
      printLog("Getting downloads directory for Android");
      return await DownloadsPathProvider.downloadsDirectory;
    }
    printLog("Getting application documents directory (iOS/other)");
    return await getApplicationDocumentsDirectory();
  }

  _requestPermissions() async {
    printLog("Requesting storage permission...");
    Map<Permission, PermissionStatus> permission = await [
      Permission.storage,
    ].request();

    printLog("Storage permission status: ${permission[Permission.storage]}");

    if (permission[Permission.storage] != PermissionStatus.granted) {
      printLog("Storage permission not granted, requesting again...");
      Map<Permission, PermissionStatus> statuses = await [
        Permission.storage,
      ].request();
      printLog(
          "Second attempt storage status: ${statuses[Permission.storage]}");
    }
  }

  Future<void> generateDocument() async {
    printLog("generateDocument() called");
    printLog("HTML content length: ${htmlContent?.length ?? 'null'}");

    final dir = await _getDownloadDirectory();
    printLog("Download directory: ${dir?.path}");

    await _requestPermissions();

    if (htmldata == null || htmldata!.isEmpty) {
      printLog("ERROR: htmldata is null or empty - cannot generate PDF");
      Fluttertoast.showToast(msg: "No data to generate PDF");
      return;
    }

    htmlContent = """ $htmldata """;
    printLog("HTML content prepared for conversion");

    final Directory appDocDirFolder =
        Directory('${dir!.path}/Ezhrm/Salary Slips');

    printLog("Checking directory: ${appDocDirFolder.path}");

    if (await appDocDirFolder.exists()) {
      printLog('Directory already exists: ${appDocDirFolder.path}');
    } else {
      printLog('Creating directory: ${appDocDirFolder.path}');
      final Directory appDocNewFolder =
          await appDocDirFolder.create(recursive: true);
      printLog('Directory created: ${appDocNewFolder.path}');
    }

    appDocDir = await _getDownloadDirectory();
    var targetPath = '${appDocDir!.path}/Ezhrm/Salary Slips';
    var targetFileName = "$_valuenew $_value";

    printLog("Target PDF path: $targetPath");
    printLog("Target PDF filename: $targetFileName.pdf");

    try {
      printLog("Starting HTML to PDF conversion...");
      final generatedPdfFile = await FlutterHtmlToPdf.convertFromHtmlContent(
        content: htmlContent,
        configuration: PrintPdfConfiguration(
          targetDirectory: targetPath,
          targetName: targetFileName,
          margins: PdfPageMargin(top: 50, bottom: 50, left: 50, right: 50),
          printOrientation: PrintOrientation.Landscape,
          printSize: PrintSize.A4,
        ),
      );

      generatedPdfFilePath = generatedPdfFile.path;
      printLog("PDF successfully generated at: $generatedPdfFilePath");

      Fluttertoast.showToast(
        msg: "Pdf Saved At \n ${appDocDir!.path}/Ezhrm/Salary Slips",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 3000,
        backgroundColor: Colors.green,
        textColor: Colors.white,
        fontSize: 12.0,
      );
    } catch (e, stack) {
      printLog("ERROR during PDF generation: $e");
      printLog("Stack trace: $stack");
      Fluttertoast.showToast(
        msg: "Failed to generate PDF: $e",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
      );
    }
  }

  Directory? appDocDir;
  var internet = 'yes';

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    getEmail();
    String monthNumber = (DateTime.now().month - 1).toString();
    _valuenew = monthNumber == "1"
        ? "Jan"
        : monthNumber == "2"
            ? "Feb"
            : monthNumber == "3"
                ? "Mar"
                : monthNumber == "4"
                    ? "Apr"
                    : monthNumber == "5"
                        ? "May"
                        : monthNumber == "6"
                            ? "Jun"
                            : monthNumber == "7"
                                ? "Jul"
                                : monthNumber == "8"
                                    ? "Aug"
                                    : monthNumber == "9"
                                        ? "Sep"
                                        : monthNumber == "10"
                                            ? "Oct"
                                            : monthNumber == "11"
                                                ? "Nov"
                                                : "Dec";
    _value = DateTime.now().year.toString();
    setState(() {
      userData = 'started';
    });
    // fetchCredit();
  }

  Future getEmail() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    SharedPreferences preferencess = await SharedPreferences.getInstance();
    SharedPreferences preferencesimg = await SharedPreferences.getInstance();
    SharedPreferences preferencesimg2 = await SharedPreferences.getInstance();
    SharedPreferences preferencesuid = await SharedPreferences.getInstance();
    SharedPreferences preferencecuid = await SharedPreferences.getInstance();
    setState(() {
      email = preferences.getString('email');
      username = preferencess.getString('username');
      ppic = preferencesimg.getString('profile');
      ppic2 = preferencesimg2.getString('profile2');
      uid = preferencesuid.getString('uid');
      cid = preferencecuid.getString('comp_id');
    });
  }

  Future fetchList() async {
    SharedPreferences preferencecuid = await SharedPreferences.getInstance();
    SharedPreferences preferencesuid = await SharedPreferences.getInstance();
    printLog("fetchList() called for month: $_valuenew, year: $_value");
    try {
      var uri = "$customurl/controller/process/app/extras.php";
      var params = {
        'uid': preferencesuid.getString('uid'),
        'cid': preferencecuid.getString('comp_id'),
        'type': 'salary_slip2',
        'month': _valuenew,
        'year': _value
      };

      printLog("API URL: $uri");
      printLog("Request params: $params");
      var formdata = FormData.fromMap(params);

      printLog("Fetching salary slip from: $uri");
      printLog("Request params: $params");

      var dio = Dio();
      var response = await dio.request(
        uri,
        options: Options(
          method: 'POST',
        ),
        data: formdata,
      );

      printLog("Response status code: ${response.statusCode}");

      data = json.decode(response.data);
      printLog("Response data: $data");

      userData = data!["data"];
      htmldata = data!["data"];

      setState(() {});
      if (userData == null) {
        printLog("Salary slip data is null");
        setState(() {
          screen = 'not found';
        });
      }

      if (htmldata != null) {
        printLog("Loading HTML into WebView...");
        loadLocalHTML();
      }

      setState(() {
        visible = true;
      });
    } catch (error) {
      printLog("Error in fetchList: $error");
      //printLog(error);
      //printLog("aman error");
    }
  }

  WebViewControllerPlus? webViewController;

  loadLocalHTML() async {
    printLog("loadLocalHTML() - preparing WebViewController");

    webViewController = WebViewControllerPlus()
      ..enableZoom(true)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            printLog("Navigation request: ${request.url}");
            if (request.url.startsWith("https://") ||
                request.url.startsWith("about:blank")) {
              return NavigationDecision.navigate;
            } else {
              return NavigationDecision.prevent;
            }
          },
        ),
      );

    if (htmldata != null) {
      printLog(
          "Loading HTML string into WebView (length: ${htmldata!.length})");
      webViewController!.loadHtmlString(
        htmldata!,
        baseUrl: "about:blank", // Add this for better iOS compatibility
      );
    } else {
      printLog("ERROR: htmldata is null in loadLocalHTML");
    }
  }

  String _value = 'start';
  String _valuenew = 'start';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        bottomNavigationBar: const bottombar_ios(),
        drawer:
            const CustomDrawer(currentScreen: AvailableDrawerScreens.salary),
        appBar: AppBar(
          title: const Text(
            'Salary Slip',
            style: TextStyle(
              color: Colors.white,
            ),
          ),
          centerTitle: true,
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
          actions: [
            userData == null || userData == 'started'
                ? const SizedBox()
                : Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(50)),
                        gradient: LinearGradient(
                          begin: Alignment.centerRight,
                          end: Alignment.centerLeft,
                          colors: [Colors.green, Colors.blue],
                        ),
                      ),
                      child: TextButton(
                        onPressed: () {
                          generateDocument();
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text(
                              'Generate Pdf',
                              style: TextStyle(
                                  fontFamily: font1, color: Colors.white),
                            ),
                            Icon(
                              Icons.arrow_circle_down,
                              color: Colors.white,
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
          ],
        ),
        backgroundColor: Colors.blue,
        body: Container(
            child: userData == 'started'
                ? Container(
                    color: Colors.white,
                    child: const Center(
                        child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'To Generate Salary Slip, Please Select Month And Year',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.grey, fontStyle: FontStyle.italic),
                      ),
                    )),
                  )
                : userData == null
                    ? Container(
                        color: Colors.white,
                        child: Center(
                            child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: screen == 'not found'
                                    ? const Text(
                                        'No Salary Slip Found',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 20,
                                        ),
                                      )
                                    : const Text(
                                        'Please Wait....',
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontSize: 20,
                                        ),
                                      ))),
                      )
                    : WebViewWidget(
                        controller: webViewController!,
                      )),
        floatingActionButton: Container(
          color: Colors.transparent,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(25, 5, 0, 5),
                child: Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(50)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.blue, Colors.indigo],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 0, 0, 0),
                    child: DropdownButtonHideUnderline(
                      child: ButtonTheme(
                        child: DropdownButton(
                            dropdownColor: Colors.black,
                            icon: const Padding(
                              padding: EdgeInsets.fromLTRB(0, 0, 5, 0),
                              child: Icon(
                                Icons.arrow_drop_down,
                                color: Colors.white,
                              ),
                            ),
                            hint: const Text(
                              'Select Month',
                              style: TextStyle(
                                  fontFamily: font1, color: Colors.white),
                            ),
                            value: _valuenew,
                            items: const [
                              DropdownMenuItem(
                                value: 'start',
                                child: Text(
                                  'Select Month',
                                  style: TextStyle(
                                      fontFamily: font1, color: Colors.white),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Jan',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'January',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Feb',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'February',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Mar',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'March',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Apr',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'April',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'May',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'May',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Jun',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'June',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Jul',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'July',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Aug',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'August',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Sep',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'September',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Oct',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'October',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Nov',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'November',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Dec',
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                  child: Text(
                                    'December',
                                    style: TextStyle(
                                        fontFamily: font1, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _valuenew = value!;
                                if (debug == 'yes') {
                                  //printLog(_valuenew);
                                }
                              });
                            }),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(50)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.blue, Colors.indigo],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 0, 0, 0),
                  child: DropdownButtonHideUnderline(
                    child: ButtonTheme(
                      child: DropdownButton(
                          icon: const Padding(
                            padding: EdgeInsets.fromLTRB(0, 0, 5, 0),
                            child: Icon(
                              Icons.arrow_drop_down,
                              color: Colors.white,
                            ),
                          ),
                          dropdownColor: Colors.black,
                          hint: const Padding(
                            padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                            child: Text(
                              'Select Year',
                              style: TextStyle(
                                  fontFamily: font1, color: Colors.white),
                            ),
                          ),
                          value: _value,
                          items: [
                            const DropdownMenuItem(
                              value: 'start',
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                child: Text(
                                  'Select Year',
                                  style: TextStyle(
                                      fontFamily: font1, color: Colors.white),
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: (currDt.year - 1).toString(),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(15, 0, 0, 0),
                                child: Text(
                                  (currDt.year - 1).toString(),
                                  style: const TextStyle(
                                      fontFamily: font1, color: Colors.white),
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: currDt.year.toString(),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(15, 0, 0, 0),
                                child: Text(
                                  currDt.year.toString(),
                                  style: const TextStyle(
                                      fontFamily: font1, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _value = value!;
                              if (debug == 'yes') {
                                //printLog(_value);
                              }
                            });
                          }),
                    ),
                  ),
                ),
              ),
              _value == 'start' || _valuenew == 'start'
                  ? Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(50)),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.grey, Colors.grey],
                        ),
                      ),
                      child: TextButton(
                        onPressed: () {
                          //printLog("aman soni");
                        },
                        child: const Text(
                          'View',
                          style:
                              TextStyle(color: Colors.white, fontFamily: font1),
                        ),
                      ),
                    )
                  : Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(50)),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black, Colors.black],
                        ),
                      ),
                      child: TextButton(
                        onPressed: () {
                          //  checkinternetconnection();

                          fetchList();
                          setState(() {
                            userData = null;
                          });
                        },
                        child: const Text(
                          'View',
                          style:
                              TextStyle(color: Colors.white, fontFamily: font1),
                        ),
                      ),
                    ),
            ],
          ),
        )
        // bottomNavigationBar: CustomBottomNavigationBar(),

        );
  }
}
