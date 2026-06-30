import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_views.dart';
import '../../dashboard/wallet_provider.dart';
import '../bills_provider.dart';

/// Écran de paiement de factures : choix du fournisseur, liste des factures
/// impayées avec sélection multiple (checkboxes), et paiement en lot.
class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  @override
  void initState() {
    super.initState();
    // Réinitialise l'état à l'ouverture.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BillsProvider>().reset();
    });
  }

  void _selectProvider(BillProvider provider) {
    final wallet = context.read<WalletProvider>();
    final code = wallet.walletCode;
    if (code == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Code portefeuille indisponible. Rechargez le tableau de bord.'),
          backgroundColor: AppColors.debit,
        ),
      );
      return;
    }
    context.read<BillsProvider>().loadFactures(code, provider);
  }

  Future<void> _pay() async {
    final bills = context.read<BillsProvider>();
    final wallet = context.read<WalletProvider>();
    if (bills.selected.isEmpty) return;
    if (bills.selectedTotal > wallet.balance) {
      _snack('Solde insuffisant pour payer ces factures.', AppColors.debit);
      return;
    }

    final confirmed = await _confirmDialog(bills);
    if (confirmed != true) return;

    try {
      final amount = await bills.pay(wallet.phone!);
      await wallet.refresh();
      if (!mounted) return;
      _snack('Paiement de ${Formatters.money(amount)} effectué ✅',
          AppColors.credit);
    } catch (e) {
      if (!mounted) return;
      _snack(e.toString(), AppColors.debit);
    }
  }

  Future<bool?> _confirmDialog(BillsProvider bills) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer le paiement'),
        content: Text(
          'Payer ${bills.selected.length} facture(s) '
          'pour un total de ${Formatters.money(bills.selectedTotal)} ?',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(110, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Payer'),
          ),
        ],
      ),
    );
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bills = context.watch<BillsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Payer une facture')),
      body: SafeArea(
        child: Column(
          children: [
            _ProviderSelector(
              current: bills.current,
              onSelect: _selectProvider,
            ),
            const Divider(height: 1),
            Expanded(child: _FacturesArea(bills: bills)),
            if (bills.status.isLoaded && bills.factures.isNotEmpty)
              _PayBar(bills: bills, onPay: _pay),
          ],
        ),
      ),
    );
  }
}

class _ProviderSelector extends StatelessWidget {
  final BillProvider? current;
  final ValueChanged<BillProvider> onSelect;

  const _ProviderSelector({required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        itemCount: kBillProviders.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final p = kBillProviders[i];
          final selected = current?.name == p.name;
          return GestureDetector(
            onTap: () => onSelect(p),
            child: Container(
              width: 84,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.business_rounded,
                      color: selected ? Colors.white : AppColors.primary),
                  const SizedBox(height: 6),
                  Text(p.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.textPrimary,
                      )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FacturesArea extends StatelessWidget {
  final BillsProvider bills;
  const _FacturesArea({required this.bills});

  @override
  Widget build(BuildContext context) {
    switch (bills.status) {
      case ViewStatus.idle:
        return const EmptyView(
            icon: Icons.touch_app_rounded,
            message: 'Choisissez un fournisseur ci-dessus');
      case ViewStatus.loading:
        return const LoadingView(message: 'Chargement des factures…');
      case ViewStatus.error:
        return ErrorView(
          message: bills.error ?? 'Erreur',
          onRetry: () {
            final wallet = context.read<WalletProvider>();
            if (wallet.walletCode != null && bills.current != null) {
              bills.loadFactures(wallet.walletCode!, bills.current!);
            }
          },
        );
      case ViewStatus.loaded:
        if (bills.factures.isEmpty) {
          return EmptyView(
            icon: Icons.check_circle_outline_rounded,
            message: 'Aucune facture impayée pour ${bills.current?.label ?? ''} 🎉',
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
              child: Row(
                children: [
                  Text('${bills.factures.length} facture(s) impayée(s)',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => bills.selectAll(
                        bills.selected.length != bills.factures.length),
                    child: Text(
                        bills.selected.length == bills.factures.length
                            ? 'Tout désélectionner'
                            : 'Tout sélectionner'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                itemCount: bills.factures.length,
                itemBuilder: (_, i) {
                  final f = bills.factures[i];
                  final selected = bills.isSelected(f.reference);
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    child: CheckboxListTile(
                      value: selected,
                      activeColor: AppColors.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (_) => bills.toggle(f.reference),
                      title: Text(f.reference,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${f.unite} · ${Formatters.date(f.dateFacture)}',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      secondary: Text(
                        Formatters.money(f.montant),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
    }
  }
}

class _PayBar extends StatelessWidget {
  final BillsProvider bills;
  final VoidCallback onPay;
  const _PayBar({required this.bills, required this.onPay});

  @override
  Widget build(BuildContext context) {
    final hasSelection = bills.selected.isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total sélectionné',
                  style: TextStyle(color: AppColors.textSecondary)),
              Text(Formatters.money(bills.selectedTotal),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: hasSelection ? onPay : null,
            child: Text(hasSelection
                ? 'Payer ${bills.selected.length} facture(s)'
                : 'Sélectionnez des factures'),
          ),
        ],
      ),
    );
  }
}
