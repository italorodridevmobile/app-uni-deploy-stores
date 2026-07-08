import 'package:get/get.dart';

import '../../../../services/ocr_service.service.dart';
class ScanDocumentsController extends GetxController {
  final OcrService ocrService = Get.find<OcrService>();

  @override
  void onReady() {
    resetData();
    super.onReady();
  }

  @override
  void onClose() {
    resetData();
    super.onClose();
  }

  resetData() {
    ocrService.scannerResult.value = null;
  }
}
