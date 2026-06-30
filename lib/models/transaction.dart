import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Types de transactions (enum côté backend).
enum TransactionType { seed, creation, deposit, withdraw, transfer, payment, unknown }

extension TransactionTypeX on TransactionType {
  static TransactionType parse(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'SEED':
        return TransactionType.seed;
      case 'CREATION':
        return TransactionType.creation;
      case 'DEPOSIT':
        return TransactionType.deposit;
      case 'WITHDRAW':
        return TransactionType.withdraw;
      case 'TRANSFER':
        return TransactionType.transfer;
      case 'PAYMENT':
        return TransactionType.payment;
      default:
        return TransactionType.unknown;
    }
  }

  String get label {
    switch (this) {
      case TransactionType.seed:
        return 'Initialisation';
      case TransactionType.creation:
        return 'Création du compte';
      case TransactionType.deposit:
        return 'Dépôt';
      case TransactionType.withdraw:
        return 'Retrait';
      case TransactionType.transfer:
        return 'Transfert';
      case TransactionType.payment:
        return 'Paiement de facture';
      case TransactionType.unknown:
        return 'Opération';
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionType.deposit:
      case TransactionType.creation:
      case TransactionType.seed:
        return Icons.south_west_rounded;
      case TransactionType.withdraw:
        return Icons.account_balance_wallet_outlined;
      case TransactionType.transfer:
        return Icons.swap_horiz_rounded;
      case TransactionType.payment:
        return Icons.receipt_long_rounded;
      case TransactionType.unknown:
        return Icons.circle_outlined;
    }
  }

  /// true = argent qui entre (crédit, vert) ; false = argent qui sort (débit, rouge).
  bool get isCredit {
    switch (this) {
      case TransactionType.deposit:
      case TransactionType.creation:
      case TransactionType.seed:
        return true;
      case TransactionType.withdraw:
      case TransactionType.transfer:
      case TransactionType.payment:
      case TransactionType.unknown:
        return false;
    }
  }

  Color get color => isCredit ? AppColors.credit : AppColors.debit;
}

/// Une ligne d'historique : `TransactionHistory` côté backend.
///
/// JSON : {id, walletPhone, amount, fees, type, description, timestamp}
class TransactionModel {
  final int? id;
  final String walletPhone;
  final double amount;
  final double fees;
  final TransactionType type;
  final String description;
  final DateTime? timestamp;

  TransactionModel({
    this.id,
    required this.walletPhone,
    required this.amount,
    required this.fees,
    required this.type,
    required this.description,
    this.timestamp,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int?,
      walletPhone: (json['walletPhone'] ?? '').toString(),
      amount: _toDouble(json['amount']),
      fees: _toDouble(json['fees']),
      type: TransactionTypeX.parse(json['type'] as String?),
      description: (json['description'] ?? '').toString(),
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.tryParse(json['timestamp'].toString()),
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }
}
