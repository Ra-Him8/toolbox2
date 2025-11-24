import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/toolbox_provider.dart';
import 'ui/toolbox_screen.dart';
import 'ui/onboarding.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ToolboxProvider())],
      child: const ToolboxApp(),
    ),
  );
}

class ToolboxApp extends StatelessWidget {
  const ToolboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toolbox',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.cyan,
            brightness: Brightness.dark
        ),
        fontFamily: 'Segoe UI',
      ),
      // FORCE ONBOARDING: We skip the check and load IntroPage directly.
      home: const IntroPage(),
    );
  }
}