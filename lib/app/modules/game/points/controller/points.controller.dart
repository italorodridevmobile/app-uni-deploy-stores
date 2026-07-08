import 'package:app_colabora_unimedjp/app/data/models/game/historic_balance.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/points.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PointsController extends GetxController {
  PointsRepository repo = PointsRepository();
  ValueNotifier<List<HistoricBalanceModel>> listPoints = ValueNotifier([]);
  ValueNotifier<bool> isLoadingEvent = ValueNotifier(false);

  @override
  void onReady() {
    getAllPurchase();
    super.onReady();
  }

  Future<void> getAllPurchase() async {
    final res = await repo.getPurchaseByUserId();

    await AuthStatusCode.getStatus(
      res,
      (message) async {
        if (res.body != null) {
          final list = (res.body as List)
              .map((i) => HistoricBalanceModel.fromMap(i))
              .toList();
          listPoints.value = list;
        }
      },
      (error) async {
        throw Exception(error);
      },
    );
  }

  setLoading(isLoading) {
    isLoadingEvent.value = isLoading;
  }
}
