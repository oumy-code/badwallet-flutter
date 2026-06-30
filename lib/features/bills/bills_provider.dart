import 'package:flutter/foundation.dart';

import '../../core/services/wallet_api.dart';
import '../../core/state/view_state.dart';
import '../../models/facture.dart';

/// Un fournisseur de factures proposé dans l'app.
class BillProvider {
  final String name; // = "unite" côté API (ISM, WOYAFAL, ...)
  final String label;
  const BillProvider(this.name, this.label);
}

/// Liste des fournisseurs affichés. Seuls ISM et WOYAFAL ont des factures
/// seedées côté backend ; les autres sont présentés mais sans factures.
const kBillProviders = <BillProvider>[
  BillProvider('ISM', 'ISM'),
  BillProvider('WOYAFAL', 'WOYAFAL'),
  BillProvider('RAPIDO', 'RAPIDO'),
  BillProvider('SENELEC', 'SENELEC'),
];

/// Gère le chargement des factures impayées d'un fournisseur, la sélection
/// multiple (checkboxes) et le paiement en lot.
class BillsProvider extends ChangeNotifier {
  final WalletApi _api;
  BillsProvider({WalletApi? api}) : _api = api ?? WalletApi();

  ViewStatus _status = ViewStatus.idle;
  ViewStatus get status => _status;

  String? _error;
  String? get error => _error;

  List<Facture> _factures = [];
  List<Facture> get factures => List.unmodifiable(_factures);

  final Set<String> _selected = {}; // références sélectionnées
  Set<String> get selected => _selected;

  BillProvider? _current;
  BillProvider? get current => _current;

  double get selectedTotal => _factures
      .where((f) => _selected.contains(f.reference))
      .fold(0.0, (sum, f) => sum + f.montant);

  bool isSelected(String ref) => _selected.contains(ref);

  void toggle(String ref) {
    _selected.contains(ref) ? _selected.remove(ref) : _selected.add(ref);
    notifyListeners();
  }

  void selectAll(bool value) {
    _selected.clear();
    if (value) {
      _selected.addAll(_factures.map((f) => f.reference));
    }
    notifyListeners();
  }

  /// Charge les factures impayées du mois pour [provider] et le wallet donné.
  Future<void> loadFactures(String walletCode, BillProvider provider) async {
    _current = provider;
    _status = ViewStatus.loading;
    _error = null;
    _factures = [];
    _selected.clear();
    notifyListeners();

    try {
      final all = await _api.getFactures(walletCode, unite: provider.name);
      _factures = all.where((f) => !f.payee).toList();
      _status = ViewStatus.loaded;
    } catch (e) {
      _error = e.toString();
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  /// Paie les factures sélectionnées. Renvoie le montant payé si succès.
  Future<double> pay(String phoneNumber) async {
    final refs = _selected.toList();
    final amount = selectedTotal;
    await _api.payFactures(
      phoneNumber: phoneNumber,
      serviceName: _current?.name ?? '',
      amount: amount,
      factureReferences: refs,
    );
    // Retire localement les factures payées.
    _factures.removeWhere((f) => refs.contains(f.reference));
    _selected.clear();
    notifyListeners();
    return amount;
  }

  void reset() {
    _status = ViewStatus.idle;
    _factures = [];
    _selected.clear();
    _current = null;
    _error = null;
  }
}
