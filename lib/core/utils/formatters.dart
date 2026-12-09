import 'package:intl/intl.dart';

final NumberFormat _decimal = NumberFormat.decimalPattern('pt');

/// Formats a value as Mozambican meticais, e.g. `22.000 MT`.
String formatMeticais(num value) => '${_decimal.format(value)} MT';

/// Formats a listing price with an optional period, e.g. `22.000 MT / mês`.
String formatPrice(num value, {String? unit}) =>
    unit == null ? formatMeticais(value) : '${formatMeticais(value)} / $unit';

/// Short price used on cards, e.g. `22.000 MT`.
String formatCompactPrice(num value) {
  if (value >= 1000000) {
    final millions = value / 1000000;
    final text = millions == millions.roundToDouble()
        ? millions.toStringAsFixed(0)
        : millions.toStringAsFixed(1);
    return '$text M MT';
  }
  return formatMeticais(value);
}
