import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_notifier.dart';
import 'providers/auth_provider.dart';
import 'providers/motivation_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/motivations/motivation_screen.dart';

void main() async {
  // Pastikan binding Flutter siap sebelum akses SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeNotifier()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkSession()),
        ChangeNotifierProvider(create: (_) => MotivationProvider()),
      ],
      child: Consumer<ThemeNotifier>(
        builder: (context, themeNotifier, _) {
          return MaterialApp(
            title: 'Delcom Motivations',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeNotifier.themeMode,

            // Router sederhana: cek status login
            home: const _AuthGate(),
          );
        },
      ),
    );
  }
}

/// Widget penentu rute berdasarkan status autentikasi.
/// Consumer<AuthProvider> akan rebuild otomatis saat login/logout.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Jika belum selesai cek sesi, tampilkan splash
    if (auth.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Arahkan berdasarkan status login
    if (auth.isLoggedIn) {
      return const MotivationScreen();
    } else {
      return const LoginScreen();
    }
  }
}
