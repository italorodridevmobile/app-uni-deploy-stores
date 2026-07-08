import 'package:get/get.dart';
import '../controller/home_collaborator.controller.dart';

class HomeCollaboratorBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeCollaboratorController>(() => HomeCollaboratorController());
  }
}
