import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class AppState extends ChangeNotifier {
  String _selectedVersion = '';
  bool _isLoading = true;
  bool _isUpdateRequired = false;

  String get selectedVersion => _selectedVersion;
  bool get isLoading => _isLoading;
  bool get isUpdateRequired => _isUpdateRequired;

  AppState() {
    _init();
  }

  Future<void> _init() async {
    await checkForUpdates();
    await _loadVersion();
  }

  Future<void> _loadVersion() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedVersion = prefs.getString('app_version') ?? '';
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setVersion(String version) async {
    final prefs = await SharedPreferences.getInstance();
    if (version.isEmpty) {
      await prefs.remove('app_version');
    } else {
      await prefs.setString('app_version', version);
    }
    _selectedVersion = version;
    notifyListeners();
  }
  
  Future<void> checkForUpdates() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final version = packageInfo.version;
      final platform = Platform.isAndroid ? "android" : "ios";

      // Using the URL provided in the requirements
      final response = await http.post(
        Uri.parse("https://login.ezhrm.in/checkversion.php"),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "version": version,
          "platform": platform,
        },
      );

      final data = jsonDecode(response.body);

      if (data["status"] == true && data["code"] == 1009) {
        _isUpdateRequired = true;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error checking for updates: $e');
    }
  }

  void reset() {
    _selectedVersion = '';
    notifyListeners();
  }
}
