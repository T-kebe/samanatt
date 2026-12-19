import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'providers/tontine_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TontineProvider(),
      child: const SamaNattApp(),
    ),
  );
}

class SamaNattApp extends StatelessWidget {
  const SamaNattApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final user = provider.utilisateurConnecte;

    return MaterialApp(
      title: 'SamaNatt',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routes: {
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
      },
      home: user == null
          ? const LoginScreen()
          : const HomeScreen(),
    );
  }
}
