import 'package:get/get.dart';

import '../controller/tickets.controller.dart';

class TicketsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TicketsController>(() => TicketsController());
  }
}
