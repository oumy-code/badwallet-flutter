import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_views.dart';
import '../../bills/screens/bills_screen.dart';
import '../../history/widgets/transaction_tile.dart';
import '../../transfers/screens/transfer_screen.dart';
import '../wallet_provider.dart';

/// Tableau de bord principal (Home) : solde, actions rapides,
/// et 5 dernières transactions.
class DashboardScreen extends StatelessWidget {
  final VoidCallback onSeeAllHistory;
  const DashboardScreen({super.key, required this.onSeeAllHistory});

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: wallet.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _Header(phone: wallet.phone ?? ''),
          const SizedBox(height: 20),
          _BalanceCard(wallet: wallet),
          const SizedBox(height: 24),
          _QuickActions(onHistory: onSeeAllHistory),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Transactions récentes',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              TextButton(
                onPressed: onSeeAllHistory,
                child: const Text('Tout voir'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _RecentList(wallet: wallet),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String phone;
  const _Header({required this.phone});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: const Icon(Icons.person_rounded, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bonjour 👋',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            Text(phone,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 15)),
          ],
        ),
        const Spacer(),
        const Icon(Icons.notifications_none_rounded, size: 26),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final WalletProvider wallet;
  const _BalanceCard({required this.wallet});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Solde disponible',
                  style: TextStyle(color: Colors.white70, fontSize: 14)),
              const Spacer(),
              GestureDetector(
                onTap: wallet.toggleBalanceVisibility,
                child: Icon(
                  wallet.balanceHidden
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (wallet.status.isLoading && wallet.wallet == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: SizedBox(
                height: 28,
                width: 28,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5),
              ),
            )
          else
            Text(
              wallet.balanceHidden
                  ? '••••••'
                  : Formatters.money(wallet.balance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.tag_rounded, color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Text(
                wallet.walletCode ?? '—',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const Spacer(),
              Text(
                wallet.wallet?.currency ?? 'XOF',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback onHistory;
  const _QuickActions({required this.onHistory});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ActionButton(
          icon: Icons.north_east_rounded,
          label: 'Transférer',
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const TransferScreen())),
        ),
        _ActionButton(
          icon: Icons.receipt_long_rounded,
          label: 'Payer',
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const BillsScreen())),
        ),
        _ActionButton(
          icon: Icons.history_rounded,
          label: 'Historique',
          onTap: onHistory,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              height: 60,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, color: AppColors.primary, size: 26),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _RecentList extends StatelessWidget {
  final WalletProvider wallet;
  const _RecentList({required this.wallet});

  @override
  Widget build(BuildContext context) {
    if (wallet.status.isError) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: ErrorView(message: wallet.error ?? 'Erreur', onRetry: wallet.refresh),
      );
    }
    if (wallet.status.isLoading && wallet.transactions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 40),
        child: LoadingView(),
      );
    }
    final recent = wallet.recentTransactions;
    if (recent.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 40),
        child: EmptyView(
            icon: Icons.inbox_rounded, message: 'Aucune transaction pour le moment'),
      );
    }
    return Column(
      children: [
        for (final tx in recent) TransactionTile(tx: tx),
      ],
    );
  }
}
