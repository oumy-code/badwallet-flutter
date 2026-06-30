/// Représente un portefeuille tel que renvoyé par
/// `GET /api/wallets/{phoneNumber}`.
///
/// JSON : {id, phoneNumber, email, balance, code, currency}
class Wallet {
  final int? id;
  final String phoneNumber;
  final String? email;
  final double balance;

  /// Code wallet (ex: "WLT-0000003") — requis pour interroger les factures.
  final String? code;
  final String currency;

  Wallet({
    this.id,
    required this.phoneNumber,
    this.email,
    required this.balance,
    this.code,
    required this.currency,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] as int?,
      phoneNumber: (json['phoneNumber'] ?? '').toString(),
      email: json['email'] as String?,
      balance: _toDouble(json['balance']),
      code: json['code'] as String?,
      currency: (json['currency'] ?? 'XOF').toString(),
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }
}
