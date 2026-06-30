import 'package:flutter/foundation.dart';

import '../../core/services/wallet_api.dart';
import '../../core/state/view_state.dart';
import '../../models/transaction.dart';
import '../../models/wallet.dart';

/// État central du portefeuille : solde, infos wallet et transactions.
///
/// Injecté via Provider, il est partagé entre le tableau de bord, l'historique
/// et les opérations (qui le rafraîchissent après un transfert / paiement).
class WalletProvider extends ChangeNotifier {
  final WalletApi _api;

  WalletProvider({WalletApi? api}) : _api = api ?? WalletApi();

  String? _phone;
  String? get phone => _phone;

  Wallet? _wallet;
  Wallet? get wallet => _wallet;

  double _balance = 0;
  double get balance => _balance;

  /// Code wallet (WLT-xxxx) nécessaire aux factures.
  String? get walletCode => _wallet?.code;

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);

  /// 5 dernières transactions pour le tableau de bord.
  List<TransactionModel> get recentTransactions =>
      _transactions.take(5).toList();

  ViewStatus _status = ViewStatus.idle;
  ViewStatus get status => _status;

  String? _error;
  String? get error => _error;

  bool _balanceHidden = false;
  bool get balanceHidden => _balanceHidden;

  void toggleBalanceVisibility() {
    _balanceHidden = !_balanceHidden;
    notifyListeners();
  }

  /// Associe l'utilisateur connecté et charge ses données.
  Future<void> bind(String phone) async {
    _phone = phone;
    await load();
  }

  /// Charge en parallèle : wallet (pour le code + email), solde et transactions.
  Future<void> load() async {
    if (_phone == null) return;
    _status = ViewStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _api.getWallet(_phone!),
        _api.getBalance(_phone!),
        _api.getTransactions(_phone!, size: 50),
      ]);

      _wallet = results[0] as Wallet;
      _balance = results[1] as double;
      _transactions = results[2] as List<TransactionModel>;
      // Tri du plus récent au plus ancien.
      _transactions.sort((a, b) {
        final da = a.timestamp ?? DateTime(1970);
        final db = b.timestamp ?? DateTime(1970);
        return db.compareTo(da);
      });

      _status = ViewStatus.loaded;
    } catch (e) {
      _error = e.toString();
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  /// Rafraîchit seulement le solde et les transactions (après une opération).
  Future<void> refresh() => load();
}
