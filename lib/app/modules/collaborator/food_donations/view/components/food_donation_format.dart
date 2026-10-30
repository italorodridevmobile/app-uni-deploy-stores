import 'package:intl/intl.dart';

abstract class FoodDonationFormat {
  static final _date = DateFormat('dd/MM/yyyy');
  static final _quantity = NumberFormat('#,##0.###', 'pt_BR');

  static String date(String? value) {
    final parsed = value == null ? null : DateTime.tryParse(value);
    return parsed == null ? '' : _date.format(parsed);
  }

  static String quantity(double? value, String? unit) {
    if (value == null) return '';
    return [_quantity.format(value), unit].whereType<String>().join(' ');
  }
}
