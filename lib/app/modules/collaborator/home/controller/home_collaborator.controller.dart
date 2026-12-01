import 'dart:async';

import 'package:app_colabora_unimedjp/app/data/keys/shared_preferences.keys.dart';
import 'package:app_colabora_unimedjp/app/data/models/collaborator/collaborator_birthday.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/collaborator/profile.repository.dart';
import 'package:app_colabora_unimedjp/app/services/checkin.services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeCollaboratorController extends GetxController {
  ProfileRepository profileRepo = ProfileRepository();
  RxBool showInfo = false.obs;
  final CheckInsService checkInService = Get.find<CheckInsService>();
  RxBool isVisibleMentalmed = false.obs;
  Timer? _timeNextCheckin;
  Rx<Duration?> durationToNextCheckIn = Rx(null);
  final RxBool stopHomeAnimations = false.obs;
  ValueNotifier<List<CollaboratorBirthDayModel>> listCollaboratorsBirthDay =
      ValueNotifier([]);

  @override
  void onInit() {
    Future.delayed(const Duration(seconds: 2), () {
      stopHomeAnimations.value = true;
      getBirthdays();
    });
    validateInfo();
    isVisible();
    defineNextCheckinLimit();
    ever(checkInService.checkInsDay, (_) => defineNextCheckinLimit());
    super.onInit();
  }

  @override
  void onClose() {
    if (_timeNextCheckin != null) _timeNextCheckin!.cancel();
    super.onClose();
  }

  getBirthdays() async {
    try {
      final res = await profileRepo.getBirthdays();
      for (var i in res.body) {
        CollaboratorBirthDayModel data = CollaboratorBirthDayModel.fromJson(i);
        listCollaboratorsBirthDay.value.add(data);
      }
    } catch (e, s) {
      print(e);
    } finally {}
  }

  validateInfo() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    bool? infoHomeStorage = sp.getBool(SHOW_INFO_HOME_KEY);

    if (infoHomeStorage != null) {
      sp.remove(SHOW_INFO_HOME_KEY);
    }
  }

  hideInfo() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    showInfo.value = false;
    sp.setBool(SHOW_INFO_HOME_KEY, false);
  }

  isVisible() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    bool res = sp.getBool(MENTALMED_VIEW_KEY) ?? false;
    isVisibleMentalmed.value = res;
  }

  formatStringCheckInLimit() {
    DateTime dateTimeCheckIn = DateTime.parse(
      checkInService.checkInsDay.first.dateTime!,
    );

    Duration duration = DateTime.now().difference(dateTimeCheckIn);

    if (duration.inHours >= 6) {
      durationToNextCheckIn.value = null;
    } else {
      durationToNextCheckIn.value = Duration(hours: 6) - duration;
    }
  }

  defineNextCheckinLimit() {
    _timeNextCheckin?.cancel();

    if (checkInService.checkInsDay.length != 1) {
      durationToNextCheckIn.value = null;
      return;
    }

    formatStringCheckInLimit();

    _timeNextCheckin = Timer.periodic(const Duration(seconds: 10), (timer) {
      formatStringCheckInLimit();
    });
  }
}
