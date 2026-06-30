import '../constants/api_constants.dart';
import '../network/api_client.dart';
import '../../models/facture.dart';
import '../../models/transaction.dart';
import '../../models/wallet.dart';

/// Couche d'accès aux données : traduit les endpoints BadWallet en méthodes Dart
/// renvoyant des modèles typés. C'est le seul endroit qui connaît la forme des URLs.
class WalletApi {
  final ApiClient _client;

  WalletApi({ApiClient? client}) : _client = client ?? ApiClient();

  /// `GET /api/wallets/{phone}` → infos complètes du portefeuille (dont `code`).
  Future<Wallet> getWallet(String phone) async {
    final data = await _client.get(ApiConstants.wallet(phone));
    return Wallet.fromJson(data as Map<String, dynamic>);
  }

  /// `GET /api/wallets/{phone}/balance` → renvoie un nombre brut (BigDecimal).
  Future<double> getBalance(String phone) async {
    final data = await _client.get(ApiConstants.balance(phone));
    if (data is num) return data.toDouble();
    return double.tryParse(data.toString()) ?? 0;
  }

  /// `GET /api/wallets/{phone}/transactions` → Page Spring (champ `content`).
  Future<List<TransactionModel>> getTransactions(
    String phone, {
    int page = 0,
    int size = 20,
  }) async {
    final data = await _client
        .get(ApiConstants.transactions(phone, page: page, size: size));
    final list = _extractContent(data);
    return list
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// `POST /api/wallets/transfer` → corps {senderPhone, receiverPhone, amount}.
  Future<void> transfer({
    required String senderPhone,
    required String receiverPhone,
    required double amount,
  }) async {
    await _client.post(ApiConstants.transfer(), body: {
      'senderPhone': senderPhone,
      'receiverPhone': receiverPhone,
      'amount': amount,
    });
  }

  /// `GET /api/external/factures/{walletCode}/current?unite=` → liste de factures.
  Future<List<Facture>> getFactures(String walletCode, {String? unite}) async {
    final data =
        await _client.get(ApiConstants.facturesCurrent(walletCode, unite: unite));
    final list = data is List ? data : _extractContent(data);
    return list
        .map((e) => Facture.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// `POST /api/wallets/pay-factures` →
  /// {phoneNumber, serviceName, amount, factureReferences[]}.
  Future<void> payFactures({
    required String phoneNumber,
    required String serviceName,
    required double amount,
    required List<String> factureReferences,
  }) async {
    await _client.post(ApiConstants.payFactures(), body: {
      'phoneNumber': phoneNumber,
      'serviceName': serviceName,
      'amount': amount,
      'factureReferences': factureReferences,
    });
  }

  /// Gère à la fois une réponse Page Spring {content:[...]} et une liste brute.
  List<dynamic> _extractContent(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['content'] is List) return data['content'] as List;
    return const [];
  }
}
