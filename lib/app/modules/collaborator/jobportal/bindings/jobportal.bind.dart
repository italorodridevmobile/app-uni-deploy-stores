import 'package:get/get.dart';

import '../controller/jobportal.controller.dart';

class JobPortalBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobPortalController>(() => JobPortalController(), fenix: true);
  }
}
