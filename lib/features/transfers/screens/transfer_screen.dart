import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/services/wallet_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/numeric_keypad.dart';
import '../../dashboard/wallet_provider.dart';

/// Écran de transfert d'argent (Send) :
/// 1) numéro du destinataire, 2) montant via pavé numérique, 3) confirmation.
class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _receiverController = TextEditingController();
  final _api = WalletApi();
  String _amount = '';
  bool _submitting = false;

  @override
  void dispose() {
    _receiverController.dispose();
    super.dispose();
  }

  double get _amountValue => double.tryParse(_amount) ?? 0;

  void _onKey(String key) {
    setState(() {
      if (key == 'back') {
        if (_amount.isNotEmpty) {
          _amount = _amount.substring(0, _amount.length - 1);
        }
      } else {
        if (_amount.length >= 9) return; // limite raisonnable
        if (_amount == '0') _amount = ''; // pas de zéro initial
        _amount += key;
      }
    });
  }

  String? _validate() {
    final wallet = context.read<WalletProvider>();
    final receiver = _receiverController.text.trim();
    if (receiver.isEmpty) return 'Saisissez le numéro du destinataire.';
    if (receiver == wallet.phone) {
      return 'Vous ne pouvez pas transférer vers votre propre numéro.';
    }
    if (_amountValue <= 0) return 'Saisissez un montant valide.';
    if (_amountValue > wallet.balance) return 'Solde insuffisant.';
    return null;
  }

  Future<void> _confirm() async {
    final err = _validate();
    if (err != null) {
      _snack(err, AppColors.debit);
      return;
    }
    final receiver = _receiverController.text.trim();
    final wallet = context.read<WalletProvider>();
    final confirmed = await _showConfirmSheet(receiver);
    if (confirmed != true) return;

    setState(() => _submitting = true);
    try {
      await _api.transfer(
        senderPhone: wallet.phone!,
        receiverPhone: receiver,
        amount: _amountValue,
      );
      await wallet.refresh();
      if (!mounted) return;
      _snack('Transfert de ${Formatters.money(_amountValue)} réussi ✅',
          AppColors.credit);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      _snack(e.toString(), AppColors.debit);
    }
  }

  Future<bool?> _showConfirmSheet(String receiver) {
    return showModalBottomSheet<bool>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Confirmer le transfert',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            _confirmRow('Destinataire', receiver),
            const Divider(height: 24),
            _confirmRow('Montant', Formatters.money(_amountValue)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmer et envoyer'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _confirmRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Transférer')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Solde : ${Formatters.money(wallet.balance)}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 16),
                    const Text('Numéro du destinataire',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _receiverController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                      ],
                      decoration: const InputDecoration(
                        hintText: 'Ex : 770000004',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Column(
                        children: [
                          const Text('Montant',
                              style: TextStyle(
                                  color: AppColors.textSecondary, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text(
                            _amount.isEmpty
                                ? '0 FCFA'
                                : Formatters.money(_amountValue),
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    NumericKeypad(onKey: _onKey),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: ElevatedButton(
                onPressed: _submitting ? null : _confirm,
                child: _submitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text('Continuer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
