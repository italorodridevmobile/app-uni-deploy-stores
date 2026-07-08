import 'package:app_colabora_unimedjp/app/data/repository/game/checkin.repository.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/historic.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/game/checkin_day.model.dart';
import '../data/models/game/checkin_historic.model.dart';
import '../data/models/game/checkin_merge.model.dart';
import '../modules/game/historic/constructors/merge_checkin.dart';
import '../modules/game/historic/enums/status_emotion_day.enum.dart';

class CheckInsService extends GetxService {
  final HistoricRepository repoHistoricCheckIn = HistoricRepository();
  final CheckInRepository repoCheckIn = CheckInRepository();

  final ValueNotifier<List<CheckInMergedModel>> allCheckInsMonth =
      ValueNotifier([]);
  final ValueNotifier<List<CheckInHistoricModel>> allCheckIns = ValueNotifier(
    [],
  );
  final ValueNotifier<String> statusEmotion = ValueNotifier(
    StatusEmotionDayEnum.naoMarcado.key,
  );
  final ValueNotifier<String> statusPhysical = ValueNotifier(
    StatusEmotionDayEnum.naoMarcado.key,
  );

  final RxList<CheckInDayModel> checkInsDay = RxList([]);
  final RxBool blockCheckIn = false.obs;

  int currentMonth = DateTime.now().month;

  Future<CheckInsService> init() async => this;

  Future<bool> hasConnection() async {
    final List<ConnectivityResult> connectivityResult = await Connectivity()
        .checkConnectivity();

    return !connectivityResult.contains(ConnectivityResult.none);
  }

  Future<void> getAllCheckInsDay({
    Function(List<CheckInDayModel>)? onSuccess,
    VoidCallback? onError,
  }) async {
    resetData();

    try {
      Response res = await repoCheckIn.getCheckInsDay();
      if (res.statusCode == 200 && res.body != null) {
        blockCheckIn.value = false;
        checkInsDay.assignAll(
          (res.body as List).map((i) => CheckInDayModel.fromJson(i)).toList(),
        );
        onSuccess?.call(checkInsDay);
      } else {
        onError?.call();
        throw Exception('Status code inválido: ${res.statusCode}');
      }
    } catch (e) {
      blockCheckIn.value = true;
      onError?.call();
    }
  }

  Future<void> updateCheckInsDay({
    VoidCallback? onSuccess,
    VoidCallback? onError,
  }) async {
    try {
      Response res = await repoCheckIn.getCheckInsDay();

      if (res.statusCode == 200 && res.body != null) {
        blockCheckIn.value = false;
        checkInsDay.assignAll(
          (res.body as List).map((i) => CheckInDayModel.fromJson(i)).toList(),
        );
        onSuccess?.call();
      } else {
        throw Exception('Status code inválido: ${res.statusCode}');
      }
    } catch (e) {
      blockCheckIn.value = true;
      onError?.call();
    }
  }

  Future<void> getHistoricMonth({
    int? newMonth,
    VoidCallback? onSuccess,
    VoidCallback? onError,
  }) async {
    currentMonth = newMonth ?? DateTime.now().month;

    try {
      Response res = await repoHistoricCheckIn.getHistoric(month: currentMonth);

      await AuthStatusCode.getStatus(
        res,
        (message) async {
          if (res.body != null) {
            final list = (res.body as List)
                .map((i) => CheckInHistoricModel.fromJson(i))
                .toList();

            allCheckIns.value = list;
            allCheckInsMonth.value = MergeCheckin.mergeCheckIns(list);

            getStatusEmotion();
            getStatusPhysic();
            onSuccess?.call();
          }
        },
        (error) async {
          onError?.call();
        },
      );
    } catch (e) {
      onError?.call();
    }
  }

  void getStatusEmotion() {
    if (allCheckInsMonth.value.isNotEmpty) {
      final data = allCheckInsMonth.value.first;
      statusEmotion.value = data.checkInFinal.isNotEmpty
          ? data.emotionalStatusFinal.toString()
          : data.emotionalStatusInit.toString();
    }
  }

  void getStatusPhysic() {
    if (allCheckInsMonth.value.isNotEmpty) {
      final data = allCheckInsMonth.value.first;
      statusPhysical.value = data.checkInFinal.isNotEmpty
          ? data.physicalStatusFinal.toString()
          : data.physicalStatusInit.toString();
    }
  }

  void resetData() {
    allCheckInsMonth.value.clear();
    allCheckIns.value.clear();
    statusEmotion.value = StatusEmotionDayEnum.naoMarcado.key;
    statusPhysical.value = StatusEmotionDayEnum.naoMarcado.key;
  }
}
