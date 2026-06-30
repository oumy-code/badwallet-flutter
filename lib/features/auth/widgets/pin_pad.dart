import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/numeric_keypad.dart';

/// Saisie d'un code PIN : affiche des points + un pavé numérique.
/// Appelle [onCompleted] dès que [length] chiffres sont saisis.
class PinPad extends StatefulWidget {
  final int length;
  final ValueChanged<String> onCompleted;

  /// Permet au parent de réinitialiser l'affichage (ex. après PIN erroné).
  final bool error;

  const PinPad({
    super.key,
    this.length = 4,
    required this.onCompleted,
    this.error = false,
  });

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _value = '';

  @override
  void didUpdateWidget(covariant PinPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    // En cas d'erreur signalée par le parent, on vide la saisie.
    if (widget.error && !oldWidget.error) {
      setState(() => _value = '');
    }
  }

  void _onKey(String key) {
    if (key == 'back') {
      if (_value.isNotEmpty) {
        setState(() => _value = _value.substring(0, _value.length - 1));
      }
      return;
    }
    if (_value.length >= widget.length) return;
    setState(() => _value += key);
    if (_value.length == widget.length) {
      widget.onCompleted(_value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.length, (i) {
            final filled = i < _value.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled
                    ? (widget.error ? AppColors.debit : AppColors.primary)
                    : Colors.transparent,
                border: Border.all(
                  color: widget.error ? AppColors.debit : AppColors.primary,
                  width: 2,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 36),
        NumericKeypad(onKey: _onKey),
      ],
    );
  }
}
