import 'package:intl/intl.dart';

class CopFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  static String format(dynamic value) {
    if (value == null) return '\$ 0';
    if (value is String) {
      double? parsed = double.tryParse(value);
      return parsed != null ? _formatter.format(parsed) : value;
    }
    if (value is num) {
      return _formatter.format(value);
    }
    return '\$ 0';
  }
}
