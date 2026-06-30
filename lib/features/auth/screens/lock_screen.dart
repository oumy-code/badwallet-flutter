import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../auth_provider.dart';
import '../widgets/pin_pad.dart';

/// Écran de déverrouillage : l'utilisateur saisit son PIN pour accéder à l'app.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _error = false;

  void _onCompleted(String pin) async {
    final ok = await context.read<AuthProvider>().unlock(pin);
    if (!ok && mounted) {
      setState(() => _error = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Code incorrect. Réessayez.'),
          backgroundColor: AppColors.debit,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.lock_outline_rounded,
                    color: AppColors.primary, size: 32),
              ),
              const SizedBox(height: 20),
              Text('Bon retour 👋',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                auth.phone == null
                    ? 'Entrez votre code pour continuer'
                    : 'Compte ${auth.phone} — entrez votre code',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 15),
              ),
              const SizedBox(height: 48),
              PinPad(onCompleted: _onCompleted, error: _error),
              const Spacer(),
              TextButton(
                onPressed: () => _confirmLogout(context),
                child: const Text('Utiliser un autre numéro',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Changer de compte ?'),
        content: const Text(
            'Cela effacera le numéro et le code enregistrés sur cet appareil.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            child: const Text('Confirmer',
                style: TextStyle(color: AppColors.debit)),
          ),
        ],
      ),
    );
  }
}
