import 'dart:async';

import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:get/get.dart';
import '../data/models/game/coins.model.dart';
import '../data/repository/game/coins.repository.dart';

class CoinsService extends GetxService {
  CoinsRepository coinsRepo = CoinsRepository();
  RxInt coins = 0.obs;

  Future<CoinsService> init() async {
    return this;
  }

  loadCoins() async {
    Response res = await coinsRepo.getCoins();
    await AuthStatusCode.getStatus(res, (message) async {
      if (res.body != null) {
        CoinsModel data = CoinsModel.fromJson(res.body);
        coins.value = data.balance!;
      }
    }, (error) async {});
  }
}
