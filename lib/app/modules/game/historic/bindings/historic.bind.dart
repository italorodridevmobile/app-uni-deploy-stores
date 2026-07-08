import 'package:get/get.dart';

import '../controller/historic.controller.dart';

class HistoricBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HistoricController>(() => HistoricController());
  }
}
