import 'package:get/get.dart';

import '../controller/classified_form.controller.dart';
import '../controller/classifieds.controller.dart';

class ClassifiedsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClassifiedsController>(() => ClassifiedsController());
  }
}

class ClassifiedFormBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClassifiedFormController>(() => ClassifiedFormController());
  }
}
