import 'package:get/get.dart';

import '../controller/exams.controller.dart';

class ExamsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExamsController>(() => ExamsController());
  }
}
