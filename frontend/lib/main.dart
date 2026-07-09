import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/colors.dart';
import 'shared/widgets/navigation_hub.dart';
import 'features/auth/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Charger le fichier .env contenant les identifiants
  await dotenv.load(fileName: ".env");

  // Initialisation de la localisation en français
  await initializeDateFormatting('fr_FR', null);

  // Initialisation de Supabase avec les variables d'environnement
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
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
