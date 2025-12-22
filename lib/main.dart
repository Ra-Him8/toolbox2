import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/toolbox_provider.dart';
import 'ui/onboarding.dart';

void main() {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ToolboxProvider())],
      child: const PixelForgeApp(),
    ),
  );
}

class PixelForgeApp extends StatelessWidget {
  const PixelForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PixelForge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00BCD4),
          brightness: Brightness.dark,
          primary: const Color(0xFF00BCD4),
          secondary: const Color(0xFF00ACC1),
          surface: const Color(0xFF1E293B),
        ),
        // Premium typography
        fontFamily: 'Segoe UI',
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
          headlineMedium: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
          bodyLarge: TextStyle(
            fontWeight: FontWeight.w400,
            letterSpacing: 0.15,
          ),
        ),
        // Enhanced UI elements
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          color: Color(0xFF1E293B),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF00BCD4),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: const Color(0xFF00BCD4),
          inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
          thumbColor: const Color(0xFF00BCD4),
          overlayColor: const Color(0xFF00BCD4).withValues(alpha: 0.2),
          trackHeight: 6,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        ),
      ),
      home: const IntroPage(),
    );
  }
}
