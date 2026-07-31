import 'dart:io' show Platform;

import 'package:app_colabora_unimedjp/app/data/environments/environment.prod.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:get/get.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/keys/shared_preferences.keys.dart';

class ConfigService extends GetxService {
  RxInt loadingQueue = 0.obs;
  final RxString versionName = "".obs;
  bool get isLoading => loadingQueue.value > 0;

  Future<ConfigService> init() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();

    versionName.value = packageInfo.version;

    return this;
  }

  increasseLoadingQueue() {
    loadingQueue.value += 1;
  }

  decreasseLoadingQueue() {
    loadingQueue.value -= 1;
  }

  Future<void> initOneSignal(String userName) async {
    OneSignal.logout();
    OneSignal.initialize(EnvironmentProd.APP_ID_ONE_SIGNAL);
    OneSignal.login(userName);
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    OneSignal.Notifications.addForegroundWillDisplayListener((ev) {
      print(ev);
    });
    OneSignal.Notifications.addClickListener((ev) {
      print(ev);
    });
  }

  Future<bool> requestPermissions() async {
    final permissions = <Permission>[
      Permission.notification,
      Permission.camera,
    ];

    if (Platform.isIOS) {
      permissions.add(Permission.calendarFullAccess);
    } else {
      permissions.add(Permission.calendarWriteOnly);
      permissions.add(Permission.scheduleExactAlarm);
      permissions.add(Permission.calendar);
    }

    final statuses = await permissions.request();

    final allGranted = statuses.values.every((s) => s.isGranted);

    final sp = await SharedPreferences.getInstance();

    await sp.setBool(PERMISSIONS_ACCEPTED, true);

    // O usuário nunca deve ficar preso nesta tela, independente de ter
    // aceitado ou negado (inclusive permanentemente) as permissões.
    Get.toNamed(RoutesApp.LOGIN);

    return allGranted;
  }

  Future<bool> hasAcceptedAndGrantedPermissions() async {
    final sp = await SharedPreferences.getInstance();

    // Basta o usuário já ter passado pela tela de permissões uma vez.
    // Não exigimos mais que todas as permissões estejam concedidas para
    // não bloquear o acesso de quem negou alguma delas.
    return sp.getBool(PERMISSIONS_ACCEPTED) ?? false;
  }
}
