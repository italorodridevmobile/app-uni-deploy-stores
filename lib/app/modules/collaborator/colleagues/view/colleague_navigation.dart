import 'package:get/get.dart';

import '../../../../routers/app_routers.dart';
import '../controller/colleague_follows.controller.dart';

/// Atalhos de navegação da rede de colegas.
class ColleagueNavigation {
  ColleagueNavigation._();

  static int _tagSequence = 0;

  /// Tag única por página, para perfis/listas empilhados não dividirem controller.
  static String nextTag(String prefix) => '$prefix:${_tagSequence++}';

  /// [userId] null abre o perfil do próprio colaborador.
  static Future<dynamic>? openProfile(String? userId) => Get.toNamed(
    RoutesApp.COLLEAGUE_PROFILE,
    arguments: userId,
    preventDuplicates: false,
  );

  static Future<dynamic>? openFollows(ColleagueFollowsArgs args) => Get.toNamed(
    RoutesApp.COLLEAGUE_FOLLOWS,
    arguments: args,
    preventDuplicates: false,
  );
}
