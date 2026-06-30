/// Une facture renvoyée par le Payment Service via la BadWallet API :
/// `GET /api/external/factures/{walletCode}/current`.
///
/// JSON : {id, reference, walletCode, unite, montant, dateFacture, payee}
class Facture {
  final int? id;
  final String reference;
  final String walletCode;

  /// Fournisseur : ISM, WOYAFAL, ...
  final String unite;
  final double montant;
  final DateTime? dateFacture;
  final bool payee;

  Facture({
    this.id,
    required this.reference,
    required this.walletCode,
    required this.unite,
    required this.montant,
    this.dateFacture,
    required this.payee,
  });

  factory Facture.fromJson(Map<String, dynamic> json) {
    return Facture(
      id: json['id'] as int?,
      reference: (json['reference'] ?? '').toString(),
      walletCode: (json['walletCode'] ?? '').toString(),
      unite: (json['unite'] ?? '').toString(),
      montant: _toDouble(json['montant']),
      dateFacture: json['dateFacture'] == null
          ? null
          : DateTime.tryParse(json['dateFacture'].toString()),
      payee: json['payee'] == true,
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }
}
