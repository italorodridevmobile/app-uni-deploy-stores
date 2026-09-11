import 'package:app_colabora_unimedjp/app/modules/collaborator/library-module/library/controller/list_movies.controller.dart';
import 'package:get/get.dart';

class ListMoviesBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListMoviesController>(() => ListMoviesController());
  }
}
