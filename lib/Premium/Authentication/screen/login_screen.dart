import '../../../utils/logger.dart';
import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../VersionSelection/bloc/version_selection_bloc.dart';
import '../../../VersionSelection/screen/version_selection_screen.dart';
import '../../Configuration/ApiUrlConfig.dart';
import '../../Dependency_Injection/dependency_injection.dart';
import '../../Get_Role_Permissions/bloc/get_role_permission_bloc.dart';
import '../User_Information/user_details.dart';
import '../User_Information/user_session.dart';
import '../bloc/auth_bloc.dart';
import '../model/user_model.dart';
import 'forgot_password_screen.dart';
import 'loading_screen.dart';

class LoginScreen extends StatefulWidget {
  final UserSession userSession;
  final UserDetails userDetails;
  final ApiUrlConfig apiUrlConfig;

  final bool isAutoGoogleLogin;

  const LoginScreen({
    super.key,
    required this.userSession,
    required this.userDetails,
    required this.apiUrlConfig,
    this.isAutoGoogleLogin = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FlutterSecureStorage storage = FlutterSecureStorage();
  // ignore: unused_field
  AppUser? _appUser; // Store AppUser in state
  // ignore: unused_field
  bool _obscureText = true;
  // ignore: unused_field
  bool _isCheckingSession = true;

  // ignore: unused_field
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  @override
  void initState() {
    super.initState();
    _checkSessionAndNavigate();
    _loadStoredEmail();
    if (widget.isAutoGoogleLogin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _signInWithGoogle();
      });
    }
  }

  Future<void> _loadStoredEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final storedEmail = prefs.getString('userEmail');
    if (storedEmail != null) {
      setState(() {
        emailController.text = storedEmail;
      });
    }
  }

  Future<bool> _checkSessionAndNavigate() async {
    try {
      printLog('LoginScreen: Checking session validity');
      final token = await widget.userSession.token;
      final id = await widget.userSession.uid;
      if (token == null || token.isEmpty || id == null) {
        printLog('LoginScreen: No valid token or user ID found');
        setState(() => _isCheckingSession = false);
        return false;
      }
      printLog('LoginScreen: Valid session found, id: $id, token: $token');

      // Navigate to LoadingScreen instead of fetching data here
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => LoadingScreen(
              userSession: widget.userSession,
              userDetails: widget.userDetails,
              apiUrlConfig: widget.apiUrlConfig,
              userId: id,
            ),
          ),
        );
      }
      return true;
      // ignore: use_build_context_synchronously
    } catch (e) {
      printLog('LoginScreen: Error while checking session validity: $e');
      setState(() => _isCheckingSession = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session validation failed')),
      );
      return false;
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      printLog('PremiumLogin: starting auto google sign in');
      // final User? currentUser = FirebaseAuth.instance.currentUser;
      // if (currentUser != null) {
      //   printLog(
      //       "PremiumLogin: User already signed in as ${currentUser.email}, signing out to ensure fresh token...");
      //   await _auth.signOut();
      //   await _googleSignIn.signOut();
      // }
      //
      // final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      // if (googleUser == null) {
      //   printLog("PremiumLogin: Google Sign-In aborted by user");
      //   return;
      // }
      //
      // final GoogleSignInAuthentication googleAuth =
      //     await googleUser.authentication;
      //
      // final credential = GoogleAuthProvider.credential(
      //   accessToken: googleAuth.accessToken,
      //   idToken: googleAuth.idToken,
      // );
      //
      // await _auth.signInWithCredential(credential);
      //
      // printLog("PremiumLogin: Google User: ${googleUser.email}");

      final headers = {
        'Content-Type': 'application/json',
      };
      final fcmToken = await widget.userDetails.getFcmToken();
      final deviceId = await widget.userDetails.getDeviceId();

      final prefs = await SharedPreferences.getInstance();

      final name = prefs.getString('display_name');
      final email = prefs.getString('userEmail');
      final body = jsonEncode({
        'name': name,
        'email': email,
        'provider': 'google',
        'deviceId': deviceId,
        'fcm_token': fcmToken
      });

      final url = Uri.parse(widget.apiUrlConfig.googleSignIn);
      final response = await http.post(url, headers: headers, body: body);

      final responseBody = jsonDecode(response.body);
      printLog('PremiumLogin: API response body is $responseBody');

      if (response.statusCode == 200) {
        final cid = responseBody['user']['company_id'];
        final appUser =
            AppUser.fromGoogleResponse(responseBody as Map<String, dynamic>);
        await widget.userSession.setUserCredentials(
          userId: appUser.id,
          userToken: appUser.token,
          sessionValidity: true,
        );
        await widget.userSession.setCId(CId: cid.toString());

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Google Sign-In Successful"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => LoadingScreen(
                userSession: widget.userSession,
                userDetails: widget.userDetails,
                apiUrlConfig: widget.apiUrlConfig,
                userId: appUser.id,
              ),
            ),
          );
        }

        // Handle Image Login
        final imageBody = jsonEncode({
          'username': 'admin',
          'password': 'testpass123',
          'companyCode': 'N$cid',
        });

        final imageUrl = Uri.parse(widget.apiUrlConfig.imageLogin);
        final imageLoginResponse =
            await http.post(imageUrl, headers: headers, body: imageBody);

        if (imageLoginResponse.statusCode == 200) {
          final imageResponseBody = jsonDecode(imageLoginResponse.body);
          String apiKey = imageResponseBody['api_key'];
          await widget.userSession.setApiKey(apiKey: apiKey);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    "Your email is not registered. Please contact the administrator")),
          );
        }
      }
    } catch (e) {
      printLog("PremiumLogin: Google Sign-In error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Google Sign-In failed")),
        );
      }
    }
  }

  Future<String> ensureDeviceId() async {
    try {
      final existingDeviceId = await widget.userDetails.getDeviceId();
      if (existingDeviceId != null && existingDeviceId.isNotEmpty) {
        printLog('LoginScreen: Using existing device ID: $existingDeviceId');
        return existingDeviceId;
      }

      final deviceInfoPlugin = DeviceInfoPlugin();
      String? newDeviceId;

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        newDeviceId = androidInfo.id; // This is ANDROID_ID
        printLog('LoginScreen: Device id is $newDeviceId');
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        newDeviceId = iosInfo.identifierForVendor;
        printLog('LoginScreen: Device id is $newDeviceId');
      }

      if (newDeviceId == null || newDeviceId.isEmpty) {
        throw Exception("Could not retrieve a valid device ID");
      }

      printLog('LoginScreen: Retrieved device ID: $newDeviceId');
      await widget.userDetails.setDeviceId(newDeviceId);
      return newDeviceId;
    } catch (e) {
      printLog('LoginScreen: Error in ensuring device ID: $e');
      return "unknown_device_id"; // or handle as needed
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final textScaler =
        MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3);
    return MultiBlocListener(
      listeners: [
        BlocListener<GetRolePermissionBloc, GetRolePermissionState>(
          // Replace UserBloc with your actual Bloc
          listener: (context, state) async {
            if (state is GetRolePermissionSuccess) {
              printLog(
                  'Permission fetched in the side bar: ${state.getRolePermission}');
              const List<String> requiredPermissions = [
                'Team Attendance',
                'Team Attendance Request',
                'Team Leave Request',
                'Team Reimbursement Request',
              ];

              final List<dynamic> permissions = state.getRolePermission;

              // Filter required permissions
              final List<Map<String, dynamic>> matchedPermissions = permissions
                  .where((item) =>
                      requiredPermissions.contains(item['permission_name']))
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList();

              printLog('Matched permissions: $matchedPermissions');

              // Store in SharedPreferences
              final prefs = await SharedPreferences.getInstance();

              // Option 1: Store full objects as JSON
              prefs.setString(
                'team_permissions',
                jsonEncode(matchedPermissions),
              );
            } else if (state is GetRolePermissionFailure) {
              printLog('Failed to fetch permissions');
            }
          },
          child: const SizedBox
              .shrink(), // Or any other widget that doesn't need to be rebuilt by the listener
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) async {
            printLog('LoginScreen: AuthBloc state changed: $state');
            if (state is AuthLoaded) {
              printLog('LoginScreen: AuthLoaded with user: ${state.user.name}');

              // ✅ Show success snackbar
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text('Login successful! Welcome ${state.user.name}'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }

              final headers = {
                'Content-Type': 'application/json',
              };

              final cId = await widget.userSession.cId;

              final body = jsonEncode({
                'username': 'admin',
                'password': 'testpass123',
                'companyCode': 'N$cId',
              });

              printLog('cid:$cId');

              // Replace this with your actual API endpoint
              final url = Uri.parse(widget.apiUrlConfig.imageLogin);

              final response =
                  await http.post(url, headers: headers, body: body);

              if (response.statusCode == 200) {
                final responseBody = jsonDecode(response.body);
                String apiKey = responseBody['api_key'];
                await widget.userSession.setApiKey(apiKey: apiKey);
                printLog(
                    'LoginScreen: Api key stored in local data ${await widget.userSession.apiKey}');
              } else {
                printLog(
                    'Login failed: ${response.statusCode} ${response.body}');
                // ignore: use_build_context_synchronously
              }

              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoadingScreen(
                      userSession: widget.userSession,
                      userDetails: widget.userDetails,
                      apiUrlConfig: widget.apiUrlConfig,
                      userId: state.user.id,
                    ),
                  ),
                );
              }
            }

            // Navigate to HomeScreen
            // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen()));
            else if (state is AuthFailure) {
              printLog('LoginScreen: AuthFailure: ${state.message}');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          // --- STRUCTURAL CHANGE: Using Scaffold with a white background ---
          return Scaffold(
            backgroundColor: Colors.white, // Set the main background to white
            body: Stack(
              children: [
                // --- LAYER 1: The blue gradient background on top ---
                Container(
                  // This container is just the blue area at the top.
                  height: screenHeight * 0.35, // Covers top 35% of the screen
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.bottomEnd,
                      end: AlignmentDirectional.topStart,
                      colors: [Color(0xFF3A96E9), Color(0xFF154C7E)],
                      stops: [0.3675, 0.9589],
                      transform: GradientRotation(290.26 * (3.1416 / 180)),
                    ),
                  ),
                ),

                // --- LAYER 2: The scrollable content (logo and form) ---
                SafeArea(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // --- Spacing to position the logo within the blue area ---
                        SizedBox(height: screenHeight * 0.08),

                        // --- The Logo ---
                        Image.asset(
                          'assets/images/ezhrm_logo.png',
                          width: screenWidth * 0.25, // Responsive logo size
                          height: screenWidth * 0.25,
                        ),

                        SizedBox(height: screenHeight * 0.05),

                        // --- The White Form Card ---
                        Container(
                          width: double.infinity,
                          // The height is now flexible, based on its content
                          padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.06, vertical: 30),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(30),
                              topRight: Radius.circular(30),
                            ),
                          ),
                          // The content of your form is exactly the same as before
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                "Welcome Back",
                                style: TextStyle(
                                    fontSize: 28 * textScaler,
                                    fontWeight: FontWeight.w600),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Enter your details below to continue",
                                style: TextStyle(
                                    fontSize: 15 * textScaler,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black54),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: screenHeight * 0.035),

                              // Email field
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextField(
                                  controller: emailController,
                                  readOnly: true,
                                  keyboardType: TextInputType.emailAddress,
                                  style: TextStyle(fontSize: 16 * textScaler),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Email ID',
                                    suffixIcon: Icon(Icons.email_outlined),
                                    contentPadding: EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 18),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Password field
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextField(
                                  controller: passwordController,
                                  obscureText: _obscureText,
                                  style: TextStyle(fontSize: 16 * textScaler),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Password',
                                    suffixIcon: IconButton(
                                      icon: Icon(_obscureText
                                          ? Icons.visibility_off
                                          : Icons.visibility),
                                      onPressed: () {
                                        setState(() {
                                          _obscureText = !_obscureText;
                                        });
                                      },
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 18),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Login button
                              SizedBox(
                                height: 58 * textScaler,
                                child: ElevatedButton(
                                  onPressed: state is AuthLoading
                                      ? null
                                      : () async {
                                          final email =
                                              emailController.text.trim();
                                          final password =
                                              passwordController.text.trim();
                                          if (email.isEmpty ||
                                              password.isEmpty) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                  content: Text(
                                                      "Please enter both email and password")),
                                            );
                                            return;
                                          }

                                          final bool? userConsented =
                                              await showDialog<bool>(
                                            context: context,
                                            barrierDismissible:
                                                false, // User must tap a button
                                            builder: (BuildContext context) {
                                              return const DataUsageDialog();
                                            },
                                          );

                                          // If user did NOT tap "Continue" (i.e., tapped Cancel or dismissed), abort login
                                          if (userConsented != true) {
                                            return; // Do nothing, stay on login screen
                                          }

                                          final deviceId =
                                              await ensureDeviceId();
                                          getIt<AuthBloc>().add(LoginSubmitted(
                                              email, password, deviceId));
                                        },
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    disabledBackgroundColor:
                                        Colors.grey.withValues(alpha: 0.5),
                                  ),
                                  child: Ink(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF268AE4),
                                          Color(0xFF095DA9)
                                        ],
                                        stops: [0.009, 0.8906],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: state is AuthLoading
                                          ? const CircularProgressIndicator(
                                              color: Colors.white)
                                          : Text(
                                              "Login",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16 * textScaler,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                    ),
                                  ),
                                ),
                              ),

                              // Forgot Password, etc.
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ForgotPasswordScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Forgot Password',
                                  style: TextStyle(
                                    fontSize: 14 * textScaler,
                                    color: Colors.blue,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.015),

                              SizedBox(height: screenHeight * 0.015),
                              TextButton(
                                onPressed: () async {
                                  final prefs =
                                      await SharedPreferences.getInstance();
                                  // ignore: use_build_context_synchronously
                                  printLog(
                                      'moving back to version selection screen');
                                  prefs.remove('app_version');
                                  if (mounted) {
                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BlocProvider(
                                          create: (context) =>
                                              getIt<VersionSelectionBloc>(),
                                          child: const VersionSelectionScreen(),
                                        ),
                                      ),
                                      (Route<dynamic> route) => false,
                                    );
                                  }
                                },
                                child: Text(
                                  'Change Version',
                                  style: TextStyle(
                                    fontSize: 14 * textScaler,
                                    color: Colors.blue,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}

class CustomInputCard extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String imageAssetPath;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const CustomInputCard({
    super.key,
    required this.label,
    required this.controller,
    required this.imageAssetPath,
    required this.keyboardType,
    this.validator,
    // ignore: library_private_types_in_public_api
  });

  @override
  _CustomInputCardState createState() => _CustomInputCardState();
}

class _CustomInputCardState extends State<CustomInputCard> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(
            0,
            _isFocused ? -20 : 0,
            0,
          ),
          child: Row(
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: _isFocused ? 12 : 16,
                  fontFamily: 'Poppins',
                  color: Colors.grey,
                ),
              ),
              const SizedBox(width: 8),
              Image.asset(
                widget.imageAssetPath,
                width: 24,
                height: 24,
                color: Colors.grey,
              ),
            ],
          ),
        ),
        TextFormField(
          focusNode: _focusNode,
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: widget.label == 'Password',
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.label,
            hintStyle: const TextStyle(
              fontSize: 16,
              fontFamily: 'Poppins',
              color: Colors.grey,
            ),
            border: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey),
            ),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }
}

class DataUsageDialog extends StatelessWidget {
  const DataUsageDialog({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 15),
      title: const Text(
        "Attention",
        style: TextStyle(
            color: Color(0xff072a99),
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
            fontSize: 20),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
              textAlign: TextAlign.start,
              text: const TextSpan(
                  style: TextStyle(
                      fontSize: 18, color: Colors.black, fontFamily: 'Poppins'),
                  children: [
                    TextSpan(
                        text: "EZHRM collects ",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                        )),
                    TextSpan(
                        text: "location data ",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        )),
                    TextSpan(
                        text:
                            "to enable attendance marking and customer visit tracking even when the ",
                        style: TextStyle(
                          fontWeight: FontWeight.normal,
                          fontFamily: 'Poppins',
                        )),
                    TextSpan(
                        text: "app is closed or not in use. ",
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold)),
                    TextSpan(
                        text:
                            "This data is also collected when the app is running in the ",
                        style: TextStyle(
                          fontWeight: FontWeight.normal,
                          fontFamily: 'Poppins',
                        )),
                    TextSpan(
                        text: "background ",
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold)),
                    TextSpan(
                        text:
                            "to ensure accurate visit logs during your working hours. ",
                        style: TextStyle(
                          fontWeight: FontWeight.normal,
                          fontFamily: 'Poppins',
                        )),
                    TextSpan(
                        text:
                            "This tracking is based on your employer's configuration. You can stop tracking by logging out or revoking permissions.",
                        style: TextStyle(
                          fontWeight: FontWeight.normal,
                          fontFamily: 'Poppins',
                        )),
                  ])),
        ],
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          style:
              ButtonStyle(foregroundColor: WidgetStateProperty.all(Colors.red)),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          style: ButtonStyle(
              foregroundColor:
                  WidgetStateProperty.all(const Color(0xff072a99))),
          child: const Text("Continue"),
        ),
      ],
    );
  }
}
