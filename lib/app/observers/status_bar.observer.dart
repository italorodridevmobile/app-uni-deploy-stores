import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StatusBarManager extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    _setStatusBar(route.settings.name ?? '');
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _setStatusBar(previousRoute?.settings.name ?? '');
    super.didPop(route, previousRoute);
  }

  void _setStatusBar(String routeName) {
    switch (routeName) {
      case RoutesApp.RECOMPENSAS:
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: AppColor.pantone382C,
            statusBarIconBrightness: Brightness.light,
          ),
        );
        break;
      case RoutesApp.DETALHES_RECOMPENSA:
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: AppColor.pantone348C,
            statusBarIconBrightness: Brightness.light,
          ),
        );
        break;
      case RoutesApp.SPLASH:
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: AppColor.pantone348C,
            statusBarIconBrightness: Brightness.dark,
          ),
        );
        break;
      case RoutesApp.INTRO_QUESTIONARIO:
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: AppColor.pantone348C,
            statusBarIconBrightness: Brightness.dark,
          ),
        );
        break;
      case RoutesApp.TABS_MENU_COLLABORATOR:
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: AppColor.pantone348C,
            statusBarIconBrightness: Brightness.dark,
          ),
        );
        break;
      case RoutesApp.TABS_MENU_PJ:
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: AppColor.pantone348C,
            statusBarIconBrightness: Brightness.dark,
          ),
        );
        break;
      default:
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: Colors.white,
            statusBarIconBrightness: Brightness.dark,
          ),
        );
    }
  }
}
