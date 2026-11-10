import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/keys/schedules_keys.dart';
import '../../../../data/models/collaborator/exam.model.dart';
import '../../../../data/repository/collaborator/exams.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../services/calendar.service.dart';
import '../../../utils/components/alerts/calendar_privacy_notice.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/extensions/date_time_extensions.dart';

class ExamsController extends GetxController {
  ExamsRepository repo = ExamsRepository();
  ValueNotifier<List<ExamModel>> listExams = ValueNotifier([]);
  final CalendarService calendarService = Get.find<CalendarService>();

  @override
  void onReady() {
    getExams();
    super.onReady();
  }

  getExams() async {
    Response res = await repo.getExams();
    await AuthStatusCode.getStatus(
      res,
      (success) {
        if (res.body != null) {
          List<ExamModel> list = [];
          for (var i in res.body) {
            ExamModel data = ExamModel.fromJson(i);
            list.add(data);
          }
          listExams.value = list;
        }
      },

      (error) async {
        await SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  eventExists(ExamModel data) {
    return calendarService.eventExists(
      calendarName: CALENDARIO_MINHA_AGENDA,
      title: getTitle(data),
    );
  }

  addMyCalendar(ExamModel data) async {
    await showCalendarPrivacyNotice(
      onConfirm: () => _scheduleExam(data),
    );
  }

  _scheduleExam(ExamModel data) async {
    await createScheduleDevice(
      title: getTitle(data),
      description: getDescription(data),
      location: data.postoTrabalho.toString(),
      startDate: DateTimeExtensions.parseDate(
        date: data.proximoPeriodo.toString(),
        hours: 8,
        minutes: 0,
        separator: '/',
      ).subtract(const Duration(days: 1)),
      endDate: DateTimeExtensions.parseDate(
        date: data.proximoPeriodo.toString(),
        hours: 17,
        minutes: 0,
        separator: '/',
      ),
    );
  }

  createScheduleDevice({
    required String title,
    required String description,
    required String location,
    required DateTime startDate,
    required DateTime endDate,
    List<String>? emails,
    List<String>? phones,
    String? link,
  }) async {
    final Event event = Event(
      title: title,
      description: description,
      location: location,
      startDate: startDate,
      endDate: endDate,
    );

    await Add2Calendar.addEvent2Cal(event)
        .then((data) async {
          await SnackbarAppComponent.show(
            Get.context!,
            text: 'Abrindo agenda...',
          );
        })
        .catchError((error) async {
          await SnackbarAppComponent.show(
            Get.context!,
            text: 'Serviço indisponível no momento.',
          );
        });
  }

  String getTitle(ExamModel data) {
    var date = formateDate(data);
    // Sem o tipo do exame: a agenda do aparelho pode sincronizar com outras
    // contas e tipos como "Demissional" revelam dado sensível.
    return 'Compromisso – Medicina Ocupacional - $date';
  }

  String getDescription(ExamModel data) {
    return 'Em caso de dúvidas, entre em contato com a Medicina Ocupacional, ramal 8629.';
  }

  String formateDate(ExamModel data) {
    var date = DateTimeExtensions.parseDate(
      date: data.proximoPeriodo.toString(),
      hours: 8,
      minutes: 0,
      separator: '/',
    );
    return DateTimeExtensions.formatDate(date.toString(), 'dd/MM/yyyy');
  }
}
