import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/state_views.dart';
import '../../../models/transaction.dart';
import '../../dashboard/wallet_provider.dart';
import '../widgets/transaction_tile.dart';

enum _Filter { all, credit, debit }

/// Écran dédié listant toutes les transactions, avec filtres.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _Filter _filter = _Filter.all;

  List<TransactionModel> _apply(List<TransactionModel> txs) {
    switch (_filter) {
      case _Filter.all:
        return txs;
      case _Filter.credit:
        return txs.where((t) => t.type.isCredit).toList();
      case _Filter.debit:
        return txs.where((t) => !t.type.isCredit).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final filtered = _apply(wallet.transactions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _Chip(
                    label: 'Toutes',
                    selected: _filter == _Filter.all,
                    onTap: () => setState(() => _filter = _Filter.all),
                  ),
                  const SizedBox(width: 8),
                  _Chip(
                    label: 'Reçues',
                    color: AppColors.credit,
                    selected: _filter == _Filter.credit,
                    onTap: () => setState(() => _filter = _Filter.credit),
                  ),
                  const SizedBox(width: 8),
                  _Chip(
                    label: 'Envoyées',
                    color: AppColors.debit,
                    selected: _filter == _Filter.debit,
                    onTap: () => setState(() => _filter = _Filter.debit),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: wallet.refresh,
                child: _buildBody(wallet, filtered),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(WalletProvider wallet, List<TransactionModel> filtered) {
    if (wallet.status.isError && wallet.transactions.isEmpty) {
      return ListView(
        children: [
          SizedBox(
            height: 400,
            child: ErrorView(
                message: wallet.error ?? 'Erreur', onRetry: wallet.refresh),
          ),
        ],
      );
    }
    if (wallet.status.isLoading && wallet.transactions.isEmpty) {
      return const LoadingView();
    }
    if (filtered.isEmpty) {
      return ListView(
        children: const [
          SizedBox(
            height: 400,
            child: EmptyView(
                icon: Icons.inbox_rounded, message: 'Aucune transaction'),
          ),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) => TransactionTile(tx: filtered[i]),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? c : AppColors.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: selected ? c : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
