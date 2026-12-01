import 'dart:async';

import 'package:app_colabora_unimedjp/app/services/init_state.service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'app/config/global/app_theme.dart';
import 'app/observers/status_bar.observer.dart';
import 'app/routers/app_pages.dart';
import 'app/routers/app_routers.dart';

void main() {
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  runZoned(
    _bootstrap,
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        if (!kReleaseMode) parent.print(zone, line);
      },
    ),
  );
}

Future<void> _bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Get.putAsync<InitStateService>(
    () async => await InitStateService().init(),
  );

  runApp(
    GetMaterialApp(
      title: 'Colabora UnimedJP',
      debugShowCheckedModeBanner: false,
      enableLog: !kReleaseMode,
      getPages: AppPages.routes,
      initialRoute: RoutesApp.SPLASH,
      theme: appThemeData,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      navigatorObservers: [StatusBarManager()],
    ),
  );
}
