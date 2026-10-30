import 'dart:typed_data';

import 'package:app_colabora_unimedjp/app/data/repository/collaborator/uni_club.repository.dart';
import 'package:get/get.dart';

class ClubController extends GetxController {
  final UniClubRepository repo = UniClubRepository();

  final Rxn<Uint8List> pdfBytes = Rxn<Uint8List>();
  final RxBool isLoading = false.obs;

  final RxBool isUnavailable = false.obs;

  @override
  void onReady() async {
    await loadDataClub();
    super.onReady();
  }

  Future<void> loadDataClub() async {
    isLoading.value = true;
    isUnavailable.value = false;

    final bytes = await repo.getClubPdf();

    pdfBytes.value = bytes;
    isUnavailable.value = bytes == null || bytes.isEmpty;
    isLoading.value = false;
  }
}
