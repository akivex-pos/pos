import 'package:intl/intl.dart';

class CopFormatter {
  CopFormatter._();

  static final NumberFormat _cop = NumberFormat.currency(
    locale: 'es_CO',
    symbol: r'$',
    decimalDigits: 0,
  );

  static String format(num value) => _cop.format(value);
}
