import 'package:get/get.dart';

import '../../../../routers/app_routers.dart';
import '../controller/colleague_follows.controller.dart';

class ColleagueNavigation {
  ColleagueNavigation._();

  static int _tagSequence = 0;

  static String nextTag(String prefix) => '$prefix:${_tagSequence++}';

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
