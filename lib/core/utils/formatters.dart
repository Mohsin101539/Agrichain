import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat _bdtFormat = NumberFormat.currency(
    locale: 'en_IN', // Fits Bangladesh grouping format (lakh/crore)
    symbol: '৳',
    decimalDigits: 0,
  );

  static final NumberFormat _usdFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 0,
  );

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  static String formatBDT(num value) {
    return _bdtFormat.format(value);
  }

  static String formatUSD(num value) {
    return _usdFormat.format(value);
  }

  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  static String formatLargeBDT(num value) {
    if (value >= 10000000) {
      double crore = value / 10000000;
      return '${crore.toStringAsFixed(1)} কোটি'; // Crore
    } else if (value >= 100000) {
      double lakh = value / 100000;
      return '${lakh.toStringAsFixed(1)} লাখ'; // Lakh
    }
    return formatBDT(value);
  }
}
