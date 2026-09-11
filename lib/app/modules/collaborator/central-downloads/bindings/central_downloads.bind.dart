import 'package:get/get.dart';

import '../controller/central_donwloads.controller.dart';

class CentralDownloadsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CentralDownloadsController>(() => CentralDownloadsController());
  }
}
