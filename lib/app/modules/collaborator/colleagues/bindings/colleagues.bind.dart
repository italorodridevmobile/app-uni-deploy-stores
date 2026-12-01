import 'package:get/get.dart';

import '../controller/colleagues_search.controller.dart';

class ColleaguesSearchBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ColleaguesSearchController>(() => ColleaguesSearchController());
  }
}

// O perfil e as listas de seguidores/seguindo não têm binding: podem empilhar
// (perfil -> seguidores -> outro perfil...), então cada página cria o próprio
// controller com uma tag única (ver ColleagueProfilePage / ColleagueFollowsPage).
