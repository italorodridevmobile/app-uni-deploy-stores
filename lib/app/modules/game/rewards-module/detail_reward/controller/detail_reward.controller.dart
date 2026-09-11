import 'package:app_colabora_unimedjp/app/data/models/game/historic_balance.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/coins.repository.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/reward.repository.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/game/reward.model.dart';
import '../../../../../services/coins.service.dart';
import '../../../../utils/components/alerts/popup_app.component.dart';

class DetailRewardController extends GetxController {
  RewardRepository rewardRepo = RewardRepository();
  CoinsRepository coinsRepo = CoinsRepository();
  final CoinsService coinsService = Get.find<CoinsService>();
  ValueNotifier<List<HistoricPurchaseModel>> listPoints = ValueNotifier([]);

  validRescueReward({required RewardModel reward}) async {
    if (!canRescueNow()) {
      await SnackbarAppComponent.show(
        Get.context!,
        text:
            'Você já realizou um resgate neste período. Um novo resgate estará disponível no próximo ciclo.',
      );
      return;
    }
  
    if ((reward.stock ?? 0) > 0) {
      await rescueReward(reward: reward);
    } else {
      await SnackbarAppComponent.show(
        Get.context!,
        text: 'Resgate indisponível no momento.',
      );
    }
  }

  int getPeriodByMonth(int month) {
    if (month >= 1 && month <= 4) return 1;
    if (month >= 5 && month <= 8) return 2;
    return 3;
  }

  bool canRescueNow() {
    final now = DateTime.now();
    final currentPeriod = getPeriodByMonth(now.month);

    return !listPoints.value.any((purchase) {
      final sameYear = purchase.purchaseDate.year == now.year;
      final samePeriod =
          getPeriodByMonth(purchase.purchaseDate.month) == currentPeriod;

      return sameYear && samePeriod;
    });
  }

  rescueReward({required RewardModel reward}) async {
    Response res = await rewardRepo.postRequestProducts(reward);
    if (res.body != null) {
      if (res.statusCode == 400) {
        await SnackbarAppComponent.show(
          Get.context!,
          text: res.body['message'],
        );
      } else if (res.statusCode == 422) {
        showAlertError();
      } else if (res.statusCode == 200) {
        await showAlertSuccess();
      }
    } else {
      await SnackbarAppComponent.show(Get.context!, text: 'Algo saiu errado.');
    }
  }

  showAlertSuccess() async {
    await PopupAppComponent.show(
      Get.context!,
      titleText: 'Recompensa resgatada',
      contentText:
          'Você acaba de trocar seus pontos por uma recompensa. Procure sua liderança para instruções de uso.',
      imageUrl: '',
      titleButton: 'Ok',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.pantone348C,
      fontSizeTitle: 18,
      onPressedConfirm: () {
        Get.toNamed(RoutesApp.TABS_MENU_COLLABORATOR);
      },
    );
  }

  showAlertError() async {
    await PopupAppComponent.show(
      Get.context!,
      titleText: 'Pontos insuficientes',
      contentText:
          'Continue acumulando pontos ou escolha outra recompensa para resgatar.',
      imageUrl: '',
      titleButton: 'Ok',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.pantone348C,
      fontSizeTitle: 18,
      onPressedConfirm: () {},
    );
  }
}
