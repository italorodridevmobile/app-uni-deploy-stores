import 'package:get/get.dart';

import '../controller/home_collaborator.controller.dart';

class TabsHomeCollaboratorBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<TabsHomeCollaboratorController>(TabsHomeCollaboratorController());
  }
}
