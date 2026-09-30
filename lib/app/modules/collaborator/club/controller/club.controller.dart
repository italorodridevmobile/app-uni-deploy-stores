import 'dart:typed_data';

import 'package:app_colabora_unimedjp/app/data/repository/collaborator/uni_club.repository.dart';
import 'package:get/get.dart';

/// Clube de benefícios: o catálogo é um único PDF enviado pelo RH no painel
/// admin e baixado do backend a cada abertura da tela.
class ClubController extends GetxController {
  final UniClubRepository repo = UniClubRepository();

  final Rxn<Uint8List> pdfBytes = Rxn<Uint8List>();
  final RxBool isLoading = false.obs;

  /// `true` quando o download terminou sem PDF (nenhum cadastrado ou falha).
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
