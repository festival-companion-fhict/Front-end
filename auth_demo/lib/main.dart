import 'package:flutter/material.dart';

import 'auth_config.dart';
import 'screens/auth_demo_screen.dart';

void main() {
  runApp(const EntraAuthDemoApp());
}

class EntraAuthDemoApp extends StatelessWidget {
  const EntraAuthDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Microsoft Entra sign-in demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const AuthDemoScreen(config: EntraAuthConfig.fromEnvironment),
    );
  }
}
