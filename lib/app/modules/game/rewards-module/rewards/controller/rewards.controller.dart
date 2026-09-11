import 'package:app_colabora_unimedjp/app/data/repository/game/reward.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../../../data/models/game/reward.model.dart';

class RewardsController extends GetxController {
  RewardRepository repo = RewardRepository();
  ValueNotifier<List<RewardModel>> listRewards = ValueNotifier([]);
  ValueNotifier<bool> isLoadingEvent = ValueNotifier(false);

  @override
  void onReady() {
    getAllRewards();
    super.onReady();
  }

  Future<void> getAllRewards() async {
    final res = await repo.getProducts();

    await AuthStatusCode.getStatus(
      res,
      (message) async {
        if (res.body != null) {
          final list = (res.body['content'] as List)
              .map((i) => RewardModel.fromJson(i))
              .toList();
          listRewards.value = list;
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
