import 'package:get/get.dart';

import '../controller/scandocument.controller.dart';

class ScanDocumentsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ScanDocumentsController>(() => ScanDocumentsController());
  }
}
