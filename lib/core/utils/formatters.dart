/// Common formatting helpers used across the app.
class Formatters {
  Formatters._();

  static String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  static String formatNumber(double value, {int fractionDigits = 2}) {
    return value.toStringAsFixed(fractionDigits);
  }
}
