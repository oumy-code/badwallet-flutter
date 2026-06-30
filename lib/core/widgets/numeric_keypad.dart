import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Pavé numérique personnalisé (type clavier de paiement mobile).
///
/// Émet une touche à chaque pression : un chiffre '0'-'9' ou 'back' (effacer).
class NumericKeypad extends StatelessWidget {
  final ValueChanged<String> onKey;

  const NumericKeypad({super.key, required this.onKey});

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'back'];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.7,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: keys.map((k) {
        if (k.isEmpty) return const SizedBox.shrink();
        return _Key(value: k, onTap: () => onKey(k));
      }).toList(),
    );
  }
}

class _Key extends StatelessWidget {
  final String value;
  final VoidCallback onTap;

  const _Key({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isBack = value == 'back';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Center(
          child: isBack
              ? const Icon(Icons.backspace_outlined,
                  size: 26, color: AppColors.textPrimary)
              : Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
        ),
      ),
    );
  }
}
