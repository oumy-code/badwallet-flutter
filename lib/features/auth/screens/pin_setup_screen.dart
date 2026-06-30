import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../auth_provider.dart';
import '../widgets/pin_pad.dart';

/// Deuxième étape de l'onboarding : création d'un code PIN à 4 chiffres
/// (saisie puis confirmation), stocké localement de façon sécurisée.
class PinSetupScreen extends StatefulWidget {
  final String phone;
  const PinSetupScreen({super.key, required this.phone});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String? _firstPin;
  bool _error = false;

  void _onCompleted(String pin) async {
    if (_firstPin == null) {
      setState(() {
        _firstPin = pin;
        _error = false;
      });
      return;
    }

    if (_firstPin != pin) {
      setState(() {
        _error = true;
        _firstPin = null; // on recommence
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Les codes ne correspondent pas. Réessayez.'),
          backgroundColor: AppColors.debit,
        ),
      );
      return;
    }

    await context
        .read<AuthProvider>()
        .register(phone: widget.phone, pin: pin);
    // L'AppGate redirige automatiquement vers le tableau de bord.
  }

  @override
  Widget build(BuildContext context) {
    final title = _firstPin == null
        ? 'Créez votre code secret'
        : 'Confirmez votre code';
    final subtitle = _firstPin == null
        ? 'Ce code à 4 chiffres protégera l\'accès à votre portefeuille.'
        : 'Saisissez à nouveau le même code pour confirmer.';

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 15)),
              const SizedBox(height: 48),
              PinPad(
                key: ValueKey(_firstPin == null ? 'first' : 'confirm'),
                onCompleted: _onCompleted,
                error: _error,
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
