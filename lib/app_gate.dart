import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/auth_provider.dart';
import 'features/auth/screens/lock_screen.dart';
import 'features/auth/screens/onboarding_screen.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/dashboard/screens/home_shell.dart';
import 'features/dashboard/wallet_provider.dart';

/// Aiguilleur racine : décide quel écran afficher selon l'état d'authentification.
///
/// - non initialisé        → Splash
/// - aucun compte local     → Onboarding (saisie numéro + création PIN)
/// - compte mais verrouillé → LockScreen (saisie du PIN)
/// - déverrouillé           → HomeShell (application)
class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().bootstrap();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.initialized) return const SplashScreen();
    if (!auth.hasAccount) return const OnboardingScreen();
    if (!auth.isUnlocked) return const LockScreen();

    // Connecté : on lie le portefeuille au numéro courant (une seule fois).
    final wallet = context.read<WalletProvider>();
    if (wallet.phone != auth.phone && auth.phone != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        wallet.bind(auth.phone!);
      });
    }
    return const HomeShell();
  }
}
