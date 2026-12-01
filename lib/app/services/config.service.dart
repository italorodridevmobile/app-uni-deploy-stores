import 'dart:io' show Platform;

import 'package:app_colabora_unimedjp/app/data/environments/environment.prod.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/keys/shared_preferences.keys.dart';

class ConfigService extends GetxService {
  RxInt loadingQueue = 0.obs;
  final RxString versionName = "".obs;
  final RxString packageName = "".obs;
  bool get isLoading => loadingQueue.value > 0;

  Future<ConfigService> init() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();

    versionName.value = packageInfo.version;
    packageName.value = packageInfo.packageName;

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
    // Log verbose do SDK nativo vai direto ao logcat/Console (fora do alcance
    // do filtro de print do Dart) e inclui IDs, tokens de push e payloads.
    OneSignal.Debug.setLogLevel(
      kReleaseMode ? OSLogLevel.none : OSLogLevel.verbose,
    );
    OneSignal.Notifications.addForegroundWillDisplayListener((ev) {
      if (kDebugMode) debugPrint('OneSignal foreground: ${ev.notification.notificationId}');
    });
    OneSignal.Notifications.addClickListener((ev) {
      if (kDebugMode) debugPrint('OneSignal click: ${ev.notification.notificationId}');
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

    Get.toNamed(RoutesApp.LOGIN);

    return allGranted;
  }

  Future<bool> hasAcceptedAndGrantedPermissions() async {
    final sp = await SharedPreferences.getInstance();

    return sp.getBool(PERMISSIONS_ACCEPTED) ?? false;
  }
}
