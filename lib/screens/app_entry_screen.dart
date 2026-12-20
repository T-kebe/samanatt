import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/tontine_provider.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class AppEntryScreen extends StatelessWidget {
  const AppEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TontineProvider>(
      builder: (context, provider, child) {
        return provider.utilisateurConnecte == null
            ? const LoginScreen()
            : const HomeScreen();
      },
    );
  }
}
