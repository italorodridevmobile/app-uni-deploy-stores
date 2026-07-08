import 'dart:io';

import 'package:app_colabora_unimedjp/app/data/models/game/conquest_user.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/conquest.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:app_colabora_unimedjp/app/modules/game/conquest/enums/type_conquest.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/popup_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/popup_double_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:app_colabora_unimedjp/app/services/process_image.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/game/conquest.model.dart';
import '../../../utils/extensions/certificate_check.dart';

class ConquestController extends GetxController {
  final ConfigService configService = Get.find<ConfigService>();
  final ProcessImageService processImageService =
      Get.find<ProcessImageService>();
  ConquestRepository repo = ConquestRepository();
  ValueNotifier<List<ConquestModel>> listEmblems = ValueNotifier([]);
  ValueNotifier<List<ConquestModel>> listCertificates = ValueNotifier([]);

  RxBool isLoading = false.obs;
  final ValueNotifier<File?> previewPhotoFile = ValueNotifier(null);
  final ValueNotifier<dynamic> photoBase64 = ValueNotifier(null);
  TextEditingController editTitleCtrl = TextEditingController();
  TextEditingController editDescriptionCtrl = TextEditingController();

  @override
  void onReady() {
    getEmblems();
    getCertificates();
    super.onReady();
  }

  @override
  void onClose() {
    resetData();
    super.onClose();
  }

  getEmblems() async {
    Response res = await repo.getConquest();
    await AuthStatusCode.getStatus(
      res,
      (message) {
        List<ConquestModel> list = [];
        if (res.body != null) {
          for (var i in res.body) {
            ConquestModel data = ConquestModel.fromJson(i);
            list.add(data);
          }
          listEmblems.value = list
              .where((el) => el.type == TypeConquestEnum.emblema.key)
              .toList();
        }
      },
      (error) async {
        await SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  getCertificates() async {
    Response res = await repo.getConquest();
    await AuthStatusCode.getStatus(
      res,
      (message) {
        List<ConquestModel> list = [];
        if (res.body != null) {
          for (var i in res.body) {
            ConquestModel data = ConquestModel.fromJson(i);
            list.add(data);
          }
          listCertificates.value = list
              .where((el) => el.type == TypeConquestEnum.certificado.key)
              .toList();
        }
      },
      (error) async {
        await SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  Future<void> sendConquest() async {
    final sp = await SharedPreferences.getInstance();

    final String? lastConquestDateStr = sp.getString('last_conquest_date');

    if (lastConquestDateStr != null) {
      final lastConquestDate = DateTime.parse(lastConquestDateStr);

      final nextAllowedDate = lastConquestDate.add(const Duration(days: 15));

      if (DateTime.now().isBefore(nextAllowedDate)) {
        await SnackbarAppComponent.show(
          Get.context!,
          text: 'Você só pode cadastrar um novo certificado a cada 15 dias.',
        );
        return;
      }
    }

    final ConquestUserModel data = ConquestUserModel(
      title: editTitleCtrl.text,
      description: editDescriptionCtrl.text,
      type: TypeConquestEnum.certificado.key,
      photo: photoBase64.value,
    );

    if (editTitleCtrl.text.isEmpty ||
        editDescriptionCtrl.text.isEmpty ||
        previewPhotoFile.value == null) {
      await SnackbarAppComponent.show(
        Get.context!,
        text: 'Preencha todos os campos e adicione a foto do certificado.',
      );
      return;
    }

    final res = await repo.postConquestToUser(data);

    await AuthStatusCode.getStatus(
      res,
      (res) async {
        await sp.setString(
          'last_conquest_date',
          DateTime.now().toIso8601String(),
        );

        showAlertSuccess(Get.context!);
        resetData();
        getCertificates();
      },
      (error) async {
        await SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  showAlertSuccess(BuildContext context) async {
    await PopupAppComponent.show(
      context,
      titleText: 'Conquista cadastrada com sucesso',
      contentText:
          'Aguarde a nossa análise, assim que aprovarmos seu certficado aparecerá na sua lista de conquistas.',
      imageUrl: '',
      titleButton: 'Ver meus certificados',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.pantone348C,
      fontSizeTitle: 18,
      onPressedConfirm: () {
        Navigator.of(context).pop();
      },
    );
  }

  showAlertDeleteCertificate({
    required BuildContext context,
    required int idConquest,
  }) async {
    await PopupDoubleAppComponent.show(
      context,
      imageUrl: '',
      titleText: 'Deseja excluir o certificado?',
      contentText: 'Essa ação não pode ser desfeita',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      titleButton1: 'Mudei de ideia',
      textColorBtn1: AppColor.pantone348C,
      borderColorBtn1: AppColor.pantone348C,
      backgroundColorBtn1: Colors.transparent,
      onPressedBtn1: () {},
      titleButton2: 'Excluir',
      textColorBtn2: Colors.white,
      backgroundColorBtn2: AppColor.pantone348C,
      borderColorBtn2: AppColor.pantone348C,
      onPressedBtn2: () {
        removeConquest(id: idConquest);
      },
    );
  }

  Future<void> removeConquest({required int id}) async {
    final res = await repo.deleteConquest(id: id);

    await AuthStatusCode.getStatus(
      res,
      (res) async {
        resetData();
        getCertificates();
        await SnackbarAppComponent.show(
          Get.context!,
          text: 'Excluído com sucesso',
        );
        Navigator.of(Get.context!).pop();
      },
      (error) async {
        await SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  Future<void> getPhotoFromCam() async {
    final result = await processImageService.getPhotoFromCam();

    if (result != null) {
      previewPhotoFile.value = result.previewFile;
      photoBase64.value = result.base64;
    }
  }

  Future<void> getPhotoFromGallery() async {
    final result = await processImageService.getPhotoFromGallery();

    if (result != null) {
      final inputImage = InputImage.fromFile(File(result.previewFile.path));
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognizedText = await recognizer.processImage(inputImage);
      final resultText = TextRecognizerVerify.validateCertificate(
        recognizedText.text,
      );

      if (resultText.valid) {
        photoBase64.value = result.base64;
        previewPhotoFile.value = result.previewFile;
      } else {
        await PopupAppComponent.show(
          Get.context!,
          titleText: 'Certificado inválido',
          contentText:
              'O certificado precisa ter carga horária de 2 (duas) ou mais horas.',
          imageUrl: '',
          titleButton: 'Entendi',
        );
      }
    }
  }

  void resetData() {
    editTitleCtrl.clear();
    editDescriptionCtrl.clear();
    previewPhotoFile.value = null;
    photoBase64.value = null;
  }
}
