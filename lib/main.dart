import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF161918),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const ARMaintenanceApp());
}

/// Root application widget
class ARMaintenanceApp extends StatelessWidget {
  const ARMaintenanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AR Periksa Komponen Rusak',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBackground,
        colorScheme: const ColorScheme.dark(
          primary: kPrimary,
          secondary: kPrimary,
          surface: Color(0xFF161918),
          onSurface: kText,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF161918),
          foregroundColor: kText,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: kText,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          shape: Border(bottom: BorderSide(color: kBorder)),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color(0xFF161918),
          indicatorColor: kSoftBlue,
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 12, color: kText),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimary,
            foregroundColor: Color(0xFF101211),
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: kPrimary,
            side: const BorderSide(color: kPrimary),
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// Alias for backwards compatibility with tests
// ignore: camel_case_types
typedef ar_maintenance = ARMaintenanceApp;
