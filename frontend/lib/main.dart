import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/colors.dart';
import 'shared/widgets/navigation_hub.dart';
import 'features/auth/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de la localisation en français
  await initializeDateFormatting('fr_FR', null);

  // Initialisation de Supabase avec les identifiants fournis
  await Supabase.initialize(
    url: 'https://kgyvtzwvtxjybtnwyaik.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtneXZ0end2dHhqeWJ0bnd5YWlrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMxNzg1MzMsImV4cCI6MjA5ODc1NDUzM30.NJEN4L2m1LMNd527H8rnp0HLhEud1Dc6R8a5lXQCQCs',
  );

  runApp(const CashControlApp());
}

class CashControlApp extends StatefulWidget {
  const CashControlApp({super.key});

  @override
  State<CashControlApp> createState() => _CashControlAppState();
}

class _CashControlAppState extends State<CashControlApp> {
  bool _isDarkTheme = true;

  void _toggleTheme() => setState(() => _isDarkTheme = !_isDarkTheme);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashControl',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkTheme ? ThemeMode.dark : ThemeMode.light,
      home: StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: AppColors.darkBackground,
              body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            );
          }
          final session = snapshot.data?.session;
          if (session != null) {
            return NavigationHub(isDarkTheme: _isDarkTheme, toggleTheme: _toggleTheme);
          }
          return const LoginScreen();
        },
      ),
    );
  }
}
