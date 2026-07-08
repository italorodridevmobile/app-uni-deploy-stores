import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/central_download.model.dart';
import 'links_central_downloads.dart';

class CentralDownloadsController extends GetxController {
  ValueNotifier<List<CentralDownloadModel>> listCentralDownloads =
      ValueNotifier([]);
  ValueNotifier<String> typeFormSelected = ValueNotifier('');

  @override
  void onInit() {
    getFormularios();
    super.onInit();
  }

  getFormularios() {
    listCentralDownloads.value = DataCentralDownloads.formulariosRH;
  }

  getCartilhas() {
    listCentralDownloads.value = DataCentralDownloads.cartilhas;
  }

  getAcordosColetivos() {
    listCentralDownloads.value = DataCentralDownloads.acordosColetivos;
  }

  getManuais() {
    listCentralDownloads.value = DataCentralDownloads.manuais;
  }

  clearData() {
    listCentralDownloads.value.clear();
  }
}
