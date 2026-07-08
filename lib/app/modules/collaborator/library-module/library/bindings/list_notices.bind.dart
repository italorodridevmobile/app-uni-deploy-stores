import 'package:app_colabora_unimedjp/app/modules/collaborator/library-module/library/controller/list_notices.controller.dart';
import 'package:get/get.dart';

class ListNoticesBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListNoticesController>(() => ListNoticesController());
  }
}
