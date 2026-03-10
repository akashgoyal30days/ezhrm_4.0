import './utils/logger.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ezhrm/app_selector_screen.dart';
import 'package:ezhrm/firebase_options.dart';
import 'package:ezhrm/premium_app_entry.dart';
import 'package:ezhrm/standard_app_entry.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Premium/fcm_service.dart';
import 'Premium/notification.dart';
import 'Premium/Dependency_Injection/dependency_injection.dart';
import 'Premium/premium_app_wrapper.dart';
import 'Standard/standard_app_wrapper.dart';
import 'VersionSelection/version_selection_wrapper.dart';
import 'package:provider/provider.dart';
import 'utils/app_state.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const String env = String.fromEnvironment('ENV',
      defaultValue: kReleaseMode ? 'production' : 'testing');
  await dotenv.load(fileName: ".env.$env");
  setupDependencies();
  
  // 1. Start Firebase init
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {}

  // 2. Start FCM init
  try {
    await FcmService.initialize();
  } catch (e) {}

  // 3. Local notifications
  try {
    await initializeNotifications();
  } catch (e) {}

  // Error logging
  try {
    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };
  } catch (e) {
    printLog('Exception caught in firebase crashlytics : $e');
  }

  // Use provider to manage app-wide version switches
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const AppRouter(),
    ),
  );
}

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    // We now just watch the app state
    final appState = context.watch<AppState>();

    // Check for mandatory updates
    if (appState.isUpdateRequired) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: UpdateRequiredScreen(),
      );
    }

    // Initial Loading State
    if (appState.isLoading) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFF416CAF)),
          ),
        ),
      );
    }

    final version = appState.selectedVersion;

    // Version-specific app trees
    switch (version) {
      case 'new_only':
        // PremiumAppWrapper has its own MaterialApp and 50+ Blocs
        return const PremiumAppWrapper();
      
      case 'old_only':
        // StandardAppWrapper has its own MaterialApp
        return const StandardAppWrapper();

      case 'both':
      case '':
      default:
        // These screens need a MaterialApp to function
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primaryColor: const Color(0xFF2E6AA1),
            fontFamily: 'Poppins',
          ),
          // If version is 'both', show selector, else show email entry
          home: version == 'both' 
            ? const AppSelectorScreen() 
            : const VersionSelectionWrapper(),
        );
    }
  }
}

class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2E6AA1), Color(0xFF154C7E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: AlertDialog(
            title: const Text("Update Available"),
            content: const Text(
                "A new version of EZHRM is available. Please update to continue using the app."),
            actions: [
              TextButton(
                onPressed: () {
                  // Exit the app
                  SystemChannels.platform.invokeMethod('SystemNavigator.pop');
                  exit(0);
                },
                child: const Text("Cancel", style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton(
                onPressed: () async {
                  Uri updateUrl;
                  if (Platform.isIOS) {
                    updateUrl = Uri.parse(
                      'https://apps.apple.com/us/app/ezhrm/id1551548072',
                    );
                  } else {
                    updateUrl = Uri.parse(
                      'https://play.google.com/store/apps/details?id=com.in30days.ezhrm',
                    );
                  }
                  if (await canLaunchUrl(updateUrl)) {
                    await launchUrl(updateUrl, mode: LaunchMode.externalApplication);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E6AA1),
                ),
                child: const Text("Update", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
