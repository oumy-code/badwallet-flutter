import 'package:intl/intl.dart';

/// Helpers de formatage (monnaie XOF, dates).
class Formatters {
  Formatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: 'FCFA',
    decimalDigits: 0,
  );

  /// 50000 -> "50 000 FCFA"
  static String money(num? amount) => _currency.format(amount ?? 0);

  /// 50000 -> "50 000" (sans symbole)
  static String number(num? amount) =>
      NumberFormat.decimalPattern('fr_FR').format(amount ?? 0);

  static final DateFormat _date = DateFormat('dd MMM yyyy · HH:mm', 'fr_FR');
  static final DateFormat _dateShort = DateFormat('dd/MM/yyyy', 'fr_FR');

  static String dateTime(DateTime? d) => d == null ? '' : _date.format(d);
  static String date(DateTime? d) => d == null ? '' : _dateShort.format(d);

  /// Parse une date ISO renvoyée par l'API (LocalDateTime / LocalDate).
  static DateTime? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }
}
