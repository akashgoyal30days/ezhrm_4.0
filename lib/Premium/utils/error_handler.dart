import 'package:flutter/material.dart';

class GlobalErrorHandler {
  // A global key used to access the Navigator's context from anywhere
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool _isDialogShowing = false;

  /// Shows a Network Error dialog with 'Cancel' and 'Try again' buttons.
  /// Returns a Future<bool> which is true if the user wants to retry.
  static Future<bool> showNetworkErrorDialog() async {
    final context = navigatorKey.currentContext;

    if (context == null) {
      // If we cannot get the context, we just return false (don't retry)
      return false;
    }

    if (_isDialogShowing) {
      // Avoid showing multiple dialogs if multiple requests fail simultaneously
      return false;
    }

    _isDialogShowing = true;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.red),
              SizedBox(width: 8),
              Text('Network Error'),
            ],
          ),
          content:
              const Text('Network issue that cause request could not process.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF416CAF), // Primary app color from main
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Try again',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    _isDialogShowing = false;
    return result ?? false;
  }
}
