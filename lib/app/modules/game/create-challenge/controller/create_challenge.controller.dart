import 'dart:io';

import 'package:app_colabora_unimedjp/app/data/models/collaborator/collaborator.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/create_challenge.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/popup_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:app_colabora_unimedjp/app/services/process_image.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/auth/user_session.model.dart';
import '../../../../data/models/game/challenge_monthly.model.dart';
import '../enums/status_challenge.enum.dart';
import '../enums/type_sector.enum.dart';

class CreateChallengeController extends GetxController {
  final ConfigService configService = Get.find<ConfigService>();

  final ProcessImageService processImageService =
      Get.find<ProcessImageService>();

  CreateChallengeRepository repo = CreateChallengeRepository();
  ValueNotifier<File?> previewPhotoFile = ValueNotifier(null);
  ValueNotifier<dynamic> photoBase64 = ValueNotifier(null);
  TextEditingController editTitleCtrl = TextEditingController();
  TextEditingController editMonthCtrl = TextEditingController();
  TextEditingController editObjectiveCtrl = TextEditingController();
  TextEditingController editRulesCtrl = TextEditingController();
  ValueNotifier<int> selectedMonth = ValueNotifier(0);
  ValueNotifier<bool> blockRegister = ValueNotifier(false);
  ValueNotifier<List<MonthlyChallengeModel>> monthlyChallenges = ValueNotifier([]);
  ValueNotifier<List<int>> availableMonths = ValueNotifier([]);
  ValueNotifier<List<CollaboratorModel>> collaborators = ValueNotifier([]);
  ValueNotifier<List<CollaboratorModel>> usersSelected = ValueNotifier([]);
  ValueNotifier<DateTime> dateInit = ValueNotifier(DateTime.now());
  ValueNotifier<DateTime> dateFinal = ValueNotifier(DateTime.now());
  ValueNotifier<int> counterTextTitleEvent = ValueNotifier(100);
  ValueNotifier<int> counterTextObjectiveEvent = ValueNotifier(200);
  ValueNotifier<int> counterTextRulesEvent = ValueNotifier(200);
  ValueNotifier<bool> isLoading = ValueNotifier(false);
  int points = 120;

  @override
  void onReady() {
    super.onReady();
    resetData();
    getMonthlyChallenges();
    getAllCollaborators();
  }

    @override
    void onClose() {
      resetData();
      super.onClose();
    }

  Future<void> getMonthlyChallenges() async {
    try {
      final res = await repo.getMonthlyChallenges();

      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            final list = (res.body as List)
                .map((e) => MonthlyChallengeModel.fromJson(e))
                .toList();

            monthlyChallenges.value = list;

            loadMonthly();
          }
        },
        (error) async {
          throw Exception(error);
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getAllCollaborators() async {
    try {
      final Response res = await repo.getCollaboratorBySector();

      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            final list = (res.body as List)
                .map((e) => CollaboratorModel.fromJson(e))
                .toList();

            collaborators.value = list;
          }
        },
        (error) async {
          throw Exception(error);
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getCollaborator() async {
    try {
      final Response res = await repo.getCollaborator('Italo Rodrigues');

      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            final list = (res.body as List)
                .map((e) => CollaboratorModel.fromJson(e))
                .toList();

            collaborators.value = list;
          }
        },
        (error) async {
          throw Exception(error);
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadMonthly() async {
    final usedMonths = monthlyChallenges.value
        .map((e) => int.tryParse(e.month.toString()) ?? 0)
        .toSet();

    availableMonths.value = List.generate(
      12,
      (index) => index + 1,
    ).where((m) => !usedMonths.contains(m)).toList();

    blockRegister.value = availableMonths.value.isEmpty;
  }

  void onChangeMonth(int month) {
    selectedMonth.value = month;
    final year = DateTime.now().year;
    final init = DateTime(year, month, 1, 0, 0, 0);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    dateInit.value = init;
    dateFinal.value = end;
    editMonthCtrl.text = getMonthName(month);
  }

  String getMonthName(int month) {
    final months = [
      'Selecione um mês',
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    return months[month];
  }

  void onClickAddUser(CollaboratorModel user) {
    final exists = usersSelected.value.any(
      (e) => e.codUsuario == user.codUsuario,
    );

    if (exists) return;
    usersSelected.value = [...usersSelected.value, user];
    collaborators.value = collaborators.value
        .where((e) => e.codUsuario != user.codUsuario)
        .toList();

    update();
  }

  void onClickRemoveUser(CollaboratorModel user) {
    usersSelected.value = usersSelected.value
        .where((e) => e.codUsuario != user.codUsuario)
        .toList();

    final exists = collaborators.value.any(
      (e) => e.codUsuario == user.codUsuario,
    );
    if (!exists) {
      collaborators.value = [...collaborators.value, user];
      collaborators.value.sort(
        (a, b) => a.nomeUsuario.compareTo(b.nomeUsuario),
      );
    }

    update();
  }

  bool isSelectedUser(CollaboratorModel user) {
    return usersSelected.value.any((e) => e.codUsuario == user.codUsuario);
  }

  Future<void> sendChallenge(BuildContext context) async {
    UserSession? user = repo.getUser().userSession.value;
    if (user != null) {
      if (usersSelected.value.isEmpty) {
        await SnackbarAppComponent.show(
          context,
          text: 'Selecione os participantes',
        );

        return;
      }

      if (selectedMonth.value == 0) {
        await SnackbarAppComponent.show(context, text: 'Selecione um mês');

        return;
      }

      final usersChallenge = usersSelected.value
          .map(
            (el) => MonthlyChallengeUserModel(
              userId: el.codUsuario,
              userName: el.nomeUsuario,
            ),
          )
          .toList();
      final formatter = DateFormat("yyyy-MM-ddTHH:mm:ss");

      final MonthlyChallengeModel data = MonthlyChallengeModel(
        title: editTitleCtrl.text,
        objective: editObjectiveCtrl.text,
        rules: editRulesCtrl.text,
        photo: photoBase64.value,
        month: selectedMonth.value,
        type: TypeSectorEnum.SETORIAL,
        collaborators: usersChallenge,
        dateInit: formatter.format(dateInit.value),
        dateFinal: formatter.format(dateFinal.value),
        points: points,
        managerId: user.userId,
        managerName: user.name,
        status: StatusCreateChallengeEnum.INICIAR,
      );

      final res = await repo.postChallenge(data);

      await AuthStatusCode.getStatus(
        res,
        (res) async {
          showAlertSuccess(context);
          resetData();
        },
        (error) async {
          await SnackbarAppComponent.show(context, text: error);
        },
      );
    }
  }

  Future<void> showAlertSuccess(BuildContext context) async {
    await PopupAppComponent.show(
      context,
      titleText: 'Desafio cadastrado com sucesso',
      contentText: 'Seu desafio foi publicado com sucesso.',
      imageUrl: '',
      titleButton: 'Voltar',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.pantone348C,
      fontSizeTitle: 18,
      onPressedConfirm: () {
        Get.offAndToNamed(RoutesApp.DESAFIO_MENSAL);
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
      previewPhotoFile.value = result.previewFile;
      photoBase64.value = result.base64;
    }
  }

  void resetData() {
    editTitleCtrl.clear();
    editMonthCtrl.clear();
    editObjectiveCtrl.clear();
    editRulesCtrl.clear();
    editMonthCtrl.clear();
    dateInit.value = DateTime.now();
    dateFinal.value = DateTime.now();
    previewPhotoFile.value = null;
    photoBase64.value = null;
    usersSelected.value = [];
    collaborators.value = [];
    selectedMonth.value = 0;
    blockRegister.value = false;
    update();
  }
}
