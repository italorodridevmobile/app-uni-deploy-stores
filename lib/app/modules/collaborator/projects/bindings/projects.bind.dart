import 'package:get/get.dart';

import '../controller/projects.controller.dart';

class ProjectsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProjectsController>(() => ProjectsController());
  }
}
