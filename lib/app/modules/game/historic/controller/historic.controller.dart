import 'package:get/get.dart';

import '../../../utils/components/dropdown_app.component.dart';


class HistoricController extends GetxController {
  List<MenuItemData> generateMonthsSelect() {
    final months = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    final currentMonth = DateTime.now().month;

    return List.generate(
      currentMonth,
      (index) => MenuItemData(label: months[index], value: index + 1),
    ).reversed.toList();
  }
}
