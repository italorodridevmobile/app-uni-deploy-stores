import 'package:intl/intl.dart';

/// Formatação de datas e quantidades das telas de doação.
abstract class FoodDonationFormat {
  static final _date = DateFormat('dd/MM/yyyy');
  static final _quantity = NumberFormat('#,##0.###', 'pt_BR');

  /// Aceita `yyyy-MM-dd` ou data e hora ISO.
  static String date(String? value) {
    final parsed = value == null ? null : DateTime.tryParse(value);
    return parsed == null ? '' : _date.format(parsed);
  }

  static String quantity(double? value, String? unit) {
    if (value == null) return '';
    return [_quantity.format(value), unit].whereType<String>().join(' ');
  }
}
