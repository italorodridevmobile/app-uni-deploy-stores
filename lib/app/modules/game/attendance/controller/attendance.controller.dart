import 'package:app_colabora_unimedjp/app/data/repository/game/historic.repository.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/date_time_extensions.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/game/checkin_historic.model.dart';
import '../../../../data/models/game/checkin_merge.model.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../utils/components/dropdown_app.component.dart';
import '../../historic/constructors/merge_checkin.dart';
import '../model/types_attendance.dart';

class AttendanceController extends GetxController {
  final MOCKED_INITIAL_DATE = DateTime(2025, 8, 6);

  HistoricRepository repo = HistoricRepository();
  ValueNotifier<List<CheckInMergedModel>> listCheckIns = ValueNotifier([]);
  ValueNotifier<StatusRoutineUser> status = ValueNotifier(StatusRoutineUser.nd);
  final ConfigService configService = Get.find<ConfigService>();
  final RxBool isErrorLoadingCheckIns = false.obs;
  final RxBool calendarLoad = false.obs;

  final Rx<DateTime> showedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;

  @override
  void onReady() {
    getHistoricMonth();
    super.onReady();
  }

  nextDateMonth() {
    showedMonth.value = DateTime(
      showedMonth.value.year,
      showedMonth.value.month + 1,
      1,
    );
  }

  backDateMonth() {
    showedMonth.value = DateTime(
      showedMonth.value.year,
      showedMonth.value.month - 1,
      1,
    );
  }

  getHistoricMonth() async {
    calendarLoad.value = true;

    Future.delayed(const Duration(milliseconds: 800), () {
      calendarLoad.value = false;
    });

    try {
      isErrorLoadingCheckIns.value = false;
      final month = showedMonth.value.month;
      Response res = await repo.getHistoric(month: month);
      await AuthStatusCode.getStatus(
        res,
        (message) async {
          resetData();
          List<CheckInHistoricModel> list = [];
          for (var i in res.body) {
            CheckInHistoricModel data = CheckInHistoricModel.fromJson(i);
            list.add(data);
          }
          List<CheckInMergedModel> listMerged = MergeCheckin.mergeCheckIns(
            list,
          );
          listCheckIns.value = listMerged;
          await validCheckIns();
        },
        (error) {
          isErrorLoadingCheckIns.value = true;
        },
      );
    } catch (e) {
      isErrorLoadingCheckIns.value = true;
    }
  }

  List<MenuItemData> generateMonthsSelect() {
    final months = [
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

    final currentMonth = DateTime.now().month;

    return List.generate(
      currentMonth,
      (index) => MenuItemData(label: months[index], value: index + 1),
    );
  }

  StatusRoutineUser? testFunctionDay(DateTime date) {
    if (date.isBefore(MOCKED_INITIAL_DATE) || date.weekday == 7) {
      return null;
    }

    var dateNow = DateTime.now().onlyDay();

    if (date.isAfter(dateNow)) {
      return null;
    }

    final checkIn = listCheckIns.value.firstWhereOrNull((c) {
      return (date.day == c.date.day);
    });

    if (checkIn == null) {
      if (date.onlyDay().isAtSameMomentAs(dateNow)) {
        return null;
      }
      return StatusRoutineUser.absent;
    }

    if (checkIn.checkInFinal.isEmpty) {
      if (checkIn.checkInInit.isEmpty) {
        return StatusRoutineUser.absent;
      }
      if (date.onlyDay().isAtSameMomentAs(dateNow)) {
        return null;
      }
      return StatusRoutineUser.delayed;
    }

    return StatusRoutineUser.constant;
  }

  validCheckIns() {
    List<CheckInMergedModel> checkIns = listCheckIns.value;

    List<DateTime> allDaysOfMonth = [];

    if (!(showedMonth.value.isBefore(
      DateTime(MOCKED_INITIAL_DATE.year, MOCKED_INITIAL_DATE.month, 1),
    ))) {
      final DateTime initialDay = MOCKED_INITIAL_DATE.isAfter(showedMonth.value)
          ? MOCKED_INITIAL_DATE
          : showedMonth.value;

      for (
        var i = initialDay;
        !(i.isAtSameMomentAs(
              DateTime(initialDay.year, initialDay.month + 1),
            )) &&
            !i.isAfter(DateTime.now());
        i = i.add(const Duration(days: 1))
      ) {
        allDaysOfMonth.add(i);
      }
    }

    final isAbsent =
        checkIns.any(
          (elem) => testFunctionDay(elem.date) == StatusRoutineUser.absent,
        ) ||
        allDaysOfMonth.any(
          (elem) => testFunctionDay(elem) == StatusRoutineUser.absent,
        );

    if (isAbsent) {
      status.value = StatusRoutineUser.absent;
      return;
    }

    final isDelayed = checkIns.any(
      (elem) => testFunctionDay(elem.date) == StatusRoutineUser.delayed,
    );

    if (isDelayed) {
      status.value = StatusRoutineUser.delayed;
      return;
    }

    final isConstant = checkIns.any(
      (elem) => testFunctionDay(elem.date) == StatusRoutineUser.constant,
    );

    if (isConstant) {
      status.value = StatusRoutineUser.delayed;
      return;
    }

    status.value = StatusRoutineUser.nd;
  }

  bool isCurrentMonth() {
    final now = DateTime.now();
    return showedMonth.value.month == now.month;
  }

  resetData() {
    listCheckIns.value.clear();
  }
}
