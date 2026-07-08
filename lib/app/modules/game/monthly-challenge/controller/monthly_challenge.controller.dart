import 'package:app_colabora_unimedjp/app/data/repository/game/monthly_challenge.repository.dart';
import 'package:app_colabora_unimedjp/app/modules/game/create-challenge/enums/status_challenge.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/popup_app.component.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/collaborator/permission.model.dart';
import '../../../../data/models/game/challenge_monthly.model.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../routers/app_routers.dart';
import '../../create-challenge/enums/permissions_manager_challenge.dart';

class MonthlyChallengeController extends GetxController {
  MonthlyChallengeRepository repo = MonthlyChallengeRepository();
  ValueNotifier<List<MonthlyChallengeModel>> listChallenges = ValueNotifier([]);
  ValueNotifier<List<MonthlyChallengeModel>> listChallengesOrdered =
      ValueNotifier([]);
  ValueNotifier<List<PermissionModel>> permissions = ValueNotifier([]);
  ValueNotifier<bool> isPermittedCreateChallenge = ValueNotifier(false);

  @override
  void onReady() {
    super.onReady();
    getMonthlyChallenges();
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
        (message) async {
          if (res.body != null) {
            final List<MonthlyChallengeModel> list = (res.body as List)
                .map((i) => MonthlyChallengeModel.fromJson(i))
                .toList();

            listChallenges.value = list;
            filter();
            getPermissions();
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

  Future<void> getPermissions() async {
    Response res = await repo.getPermissionsManager();

    await AuthStatusCode.getStatus(
      res,
      (success) {
        if (res.body != null) {
          final List<PermissionModel> list = (res.body as List)
              .map((i) => PermissionModel.fromJson(i))
              .toList();

          permissions.value = list;
          for (var item in permissions.value) {
            if (item.title == PermissionsManagerEnum.CRIAR_DESAFIO_MENSAL) {
              isPermittedCreateChallenge.value = true;
            }
          }
        }
      },
      (error) {
        throw Exception(error);
      },
    );
  }

  Future<void> filter() async {
    final List<MonthlyChallengeModel> orderedList =
        List<MonthlyChallengeModel>.from(listChallenges.value)..sort((a, b) {
          final int monthA = int.tryParse(a.month.toString()) ?? 0;

          final int monthB = int.tryParse(b.month.toString()) ?? 0;

          return monthA.compareTo(monthB);
        });

    orderedList.add(MonthlyChallengeModel());

    listChallengesOrdered.value = orderedList;
    listChallengesOrdered.notifyListeners();
    update();
  }

  String validateChallengesCompleted(List<MonthlyChallengeModel> challenges) {
    final validChallenges = challenges.where((e) => e.title != null).toList();

    if (validChallenges.isEmpty) {
      return StatusCreateChallengeEnum.SEM_DESAFIOS;
    }

    final allCompleted = validChallenges.every(
      (e) =>
          e.status?.toString().toUpperCase() ==
          StatusCreateChallengeEnum.CONCLUIDO,
    );

    return allCompleted
        ? StatusCreateChallengeEnum.TODOS_COMPLETADOS
        : StatusCreateChallengeEnum.NAO_COMPLETADO;
  }

  validCreateChallenge() {
    if (isPermittedCreateChallenge.value == true) {
      Get.toNamed(RoutesApp.CRIAR_DESAFIO_MENSAL);
    } else {
      showAlertAccessManager();
    }
  }

  showAlertAccessManager() async {
    await PopupAppComponent.show(
      Get.context!,
      imageUrl: '',
      titleText: 'Acesso indisponível',
      contentText:
          'No momento, seu perfil não possui permissão para cadastrar metas. Caso necessário, entre em contato com o DHO para mais informações.',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      titleButton: 'Entendi',
    );
  }

  resetData() {
    listChallenges.value = [];
    listChallengesOrdered.value = [];
    permissions.value = [];
    isPermittedCreateChallenge.value = false;
  }
}
