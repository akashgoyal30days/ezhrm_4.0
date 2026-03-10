import 'package:flutter/material.dart';
import 'package:ezhrm/standard_app_entry.dart';

class StandardAppWrapper extends StatelessWidget {
  const StandardAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EZHRM Standard',
      theme: ThemeData(
        useMaterial3: false,
        primaryColor: const Color(0xFF2E6AA1),
      ),
      themeMode: ThemeMode.light,
      home: const OldAppEntry(),
    );
  }
}
