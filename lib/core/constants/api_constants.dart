/// Constantes liées à l'API BadWallet.
///
/// ⚠️ IMPORTANT — choix de la base URL selon la cible :
/// - Émulateur Android : `localhost` du PC = `10.0.2.2`
/// - Téléphone physique (USB/WiFi) : mettre l'IP locale du PC, ex. `192.168.1.10`
/// - Navigateur Web / Desktop : `localhost`
///
/// Modifiez simplement [host] ci-dessous selon votre cas.
class ApiConstants {
  ApiConstants._();

  /// Hôte du backend. `10.0.2.2` = alias émulateur Android vers le `localhost` du PC.
  static const String host = '10.0.2.2';

  /// Port de la BadWallet API (Spring Boot).
  static const int port = 8080;

  /// URL de base complète.
  static String get baseUrl => 'http://$host:$port';

  // ── Endpoints ───────────────────────────────────────────────
  static String wallet(String phone) => '$baseUrl/api/wallets/$phone';
  static String balance(String phone) => '$baseUrl/api/wallets/$phone/balance';
  static String transactions(String phone, {int page = 0, int size = 20}) =>
      '$baseUrl/api/wallets/$phone/transactions?page=$page&size=$size';
  static String transfer() => '$baseUrl/api/wallets/transfer';
  static String payFactures() => '$baseUrl/api/wallets/pay-factures';
  static String facturesCurrent(String walletCode, {String? unite}) {
    final base = '$baseUrl/api/external/factures/$walletCode/current';
    return (unite == null || unite.isEmpty) ? base : '$base?unite=$unite';
  }

  /// Délai max d'une requête réseau.
  static const Duration timeout = Duration(seconds: 15);
}
