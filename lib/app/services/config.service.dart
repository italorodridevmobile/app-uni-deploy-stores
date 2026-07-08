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
    final hasPermanentlyDenied = statuses.values.any(
      (s) => s.isPermanentlyDenied,
    );

    final sp = await SharedPreferences.getInstance();

    await sp.setBool(PERMISSIONS_ACCEPTED, true);

    if (hasPermanentlyDenied) {
      await openAppSettings();
    } else {
      Get.toNamed(RoutesApp.LOGIN);
    }

    return allGranted;
  }

  Future<bool> hasAcceptedAndGrantedPermissions() async {
    final sp = await SharedPreferences.getInstance();

    final hasAccepted = sp.getBool(PERMISSIONS_ACCEPTED) ?? false;

    if (!hasAccepted) return false;

    final permissions = <Permission>[
      Permission.notification,
      Permission.camera,
    ];

    if (Platform.isIOS) {
      permissions.add(Permission.calendarFullAccess);
    } else {
      permissions.add(Permission.calendarWriteOnly);
      permissions.add(Permission.scheduleExactAlarm);
    }

    final statuses = await Future.wait(permissions.map((p) => p.isGranted));

    final allGranted = statuses.every((s) => s);

    return allGranted;
  }
}
