import 'package:app_colabora_unimedjp/app/modules/collaborator/library-module/library/controller/list_musics.controller.dart';
import 'package:get/get.dart';

class ListMusicsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListMusicsController>(() => ListMusicsController());
  }
}
