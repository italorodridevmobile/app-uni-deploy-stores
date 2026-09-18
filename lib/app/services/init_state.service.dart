import 'package:app_colabora_unimedjp/app/modules/collaborator/home/controller/home_collaborator.controller.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:app_colabora_unimedjp/app/services/biometric.service.dart';
import 'package:app_colabora_unimedjp/app/services/calendar.service.dart';
import 'package:app_colabora_unimedjp/app/services/checkin.services.dart';
import 'package:app_colabora_unimedjp/app/services/coins.service.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:app_colabora_unimedjp/app/services/face_scanner.service.dart';
import 'package:app_colabora_unimedjp/app/services/feed_notices.service.dart';
import 'package:app_colabora_unimedjp/app/services/mentalmed.service.dart';
import 'package:app_colabora_unimedjp/app/services/notifications.service.dart';
import 'package:app_colabora_unimedjp/app/services/ocr_service.service.dart';
import 'package:app_colabora_unimedjp/app/services/player.services.dart';
import 'package:app_colabora_unimedjp/app/services/process_image.service.dart';
import 'package:app_colabora_unimedjp/app/services/profile.service.dart';
import 'package:get/get.dart';

import '../data/repository/collaborator/protocol_version.repository.dart';

class InitStateService extends GetxService {
  final RxString versionName = "Carregando...".obs;
  final RxBool loadContent = false.obs;
  final RxBool unsupportedVersion = false.obs;
  final RxBool errorLoadData = false.obs;
  final ProtocolVersionRepository protoRepo = ProtocolVersionRepository();

  Future<InitStateService> init() async {
    await initServices();
    return this;
  }

  initServices() async {
    try {
      await Get.putAsync<ConfigService>(
        () async => await ConfigService().init(),
      );
      await Get.putAsync<CalendarService>(
        () async => await CalendarService().init(),
      );
      await Get.putAsync<ProcessImageService>(
        () async => await ProcessImageService().init(),
      );
      await Get.putAsync<AuthenticationService>(
        () async => await AuthenticationService().init(),
      );
      await Get.putAsync<BiometricService>(
        () async => await BiometricService().init(),
      );
      await Get.putAsync<ProfileService>(
        () async => await ProfileService().init(),
      );
      await Get.putAsync<CoinsService>(() async => await CoinsService().init());
      await Get.putAsync<CheckInsService>(
        () async => await CheckInsService().init(),
      );
      Get.put<HomeCollaboratorController>(
        HomeCollaboratorController(),
        permanent: true,
      );
      await Get.putAsync<PlayerService>(
        () async => await PlayerService().init(),
      );
      await Get.putAsync<FaceScannerService>(
        () async => await FaceScannerService().init(),
      );
      await Get.putAsync<OcrService>(() async => await OcrService().init());
      await Get.putAsync<MentalMedService>(
        () async => await MentalMedService().init(),
      );
      await Get.putAsync<FeedNoticeService>(
        () async => await FeedNoticeService().init(),
      );
      await NotificationService.initialize();
    } catch (e) {
      errorLoadData.value = true;
    }
  }
}
