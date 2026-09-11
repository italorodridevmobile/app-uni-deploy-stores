import 'package:app_colabora_unimedjp/app/data/models/game/checkin.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/checkin.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/home/controller/home_collaborator.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/services/checkin.services.dart';
import 'package:app_colabora_unimedjp/app/services/notifications.service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/snackbar.component.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:add_2_calendar/add_2_calendar.dart';
import '../../../../config/colors/colors.dart';
import '../../../../data/models/game/checkin_day.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/popup_app.component.dart';
import '../../../utils/components/alerts/popup_double_app.component.dart';
import '../../historic/enums/status_emotion_checkin.enum.dart';
import 'package:in_app_review/in_app_review.dart';

class CheckInController extends GetxController {
  final HomeCollaboratorController homeController =
      Get.find<HomeCollaboratorController>();
  final CheckInsService checkInService = Get.find<CheckInsService>();
  CheckInRepository repo = CheckInRepository();
  ValueNotifier<CheckInModel> checkInDay = ValueNotifier(CheckInModel());
  final InAppReview inAppReview = InAppReview.instance;

  completedCheckIns() {
    return checkInService.checkInsDay.length == 2 ? false : true;
  }

  validNextStep({
    required BuildContext context,
    required VoidCallback onNextCheckInMotion,
    required VoidCallback onNextCheckInPhysic,
  }) async {
    await checkInService.getAllCheckInsDay(
      onSuccess: (checkInsDay) async {
        final emotionalStatus = checkInDay.value.emotionalStatus;
        final physicalStatus = checkInDay.value.physicalStatus;

        if (checkInsDay.length == 2) {
          await SnackbarComponent.show(
            context,
            text: 'Você já realizou seus check-ins de hoje',
            backgroundColor: AppColor.pantone7722C,
            textColor: Colors.white,
          );
          Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
        } else {
          if (checkInsDay.length < 2) {
            if (emotionalStatus == StatusEmotionCheckInEnum.naoMarcado.code ||
                emotionalStatus == null) {
              onNextCheckInMotion();
              return;
            }

            if (physicalStatus == StatusEmotionCheckInEnum.naoMarcado.code ||
                physicalStatus == null) {
              onNextCheckInPhysic();
            }
          }
        }
      },
      onError: () async {
        Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
        await SnackbarAppComponent.show(
          Get.context!,
          text: 'Serviço indisponível no momento, tente mais tarde',
        );
      },
    );
  }

  bool isSunday() {
    DateTime now = DateTime.now();
    return now.weekday == DateTime.sunday;
  }

  setStatusCheckInPhysical(indexLevel) {
    checkInDay.value.physicalStatus = indexLevel;
  }

  setStatusCheckInMotion(indexLevel) {
    checkInDay.value.emotionalStatus = indexLevel;
  }

  validNextCheckInDay(BuildContext context) async {
    Response res = await repo.getCheckInsDay();

    await AuthStatusCode.getStatus(
      res,
      (message) async {
        List<CheckInDayModel> list = [];

        for (var i in res.body) {
          CheckInDayModel data = CheckInDayModel.fromJson(i);
          list.add(data);
        }

        if (list.isEmpty) {
          await saveCheckInInit(context);
        } else if (list.length == 1) {
          await saveCheckInFinal(context);
        } else if (list.length >= 2) {
          Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
        }
      },
      (error) async {
        Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
        await SnackbarAppComponent.show(
          Get.context!,
          text: 'Serviço indisponível no momento, tente mais tarde',
        );
      },
    );
  }

  saveCheckInInit(BuildContext context) async {
    checkInDay.value.type = 0;

    Response res = await repo.postCheckIn(checkInDay.value);
    if (res.statusCode == 200 || res.statusCode == 201) {
      checkInService.updateCheckInsDay(
        onSuccess: () async {
          await resetData();
          showAlertCheckIn();
          scheduleCheckInFinal();
          homeController.defineNextCheckinLimit();
        },
        onError: () {
          checkInService.getAllCheckInsDay(
            onSuccess: (checkIns) {
              Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
            },
            onError: () {
              Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
            },
          );
        },
      );
    } else {
      checkInService.getAllCheckInsDay(
        onSuccess: (checkIns) {
          Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
        },
        onError: () {
          Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
        },
      );
    }
  }

  saveCheckInFinal(BuildContext context) async {
    checkInDay.value.type = 1;

    Response res = await repo.postCheckIn(checkInDay.value);
    if (res.statusCode == 200 || res.statusCode == 201) {
      checkInService.updateCheckInsDay(
        onSuccess: () async {
          await resetData();
          showAlertCheckIn();
          scheduleCheckInFinal();
          requestReview();
        },
        onError: () {
          checkInService.getAllCheckInsDay();
        },
      );
    } else {
      checkInService.getAllCheckInsDay();
      await SnackbarComponent.show(
        Get.context!,
        text: 'Algo saiu errado, tente novamente',
        textColor: AppColor.pantone7722C,
      );
      Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
    }
  }

  resetData() {
    checkInDay.value = CheckInModel();
    checkInService.resetData();
  }

  Future showAlertCheckIn() async {
    await PopupDoubleAppComponent.show(
      Get.context!,
      isWidgetDescription: true,
      imageUrl: '',
      titleText: 'Check-in realizado com sucesso',
      contentText: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextComponent(
            textAlign: TextAlign.center,
            value:
                'Você acabou de acumular pontos! \n Continue registrando seu bem-estar \n e acumule ainda mais pontos.',
          ),
        ],
      ),
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      titleButton1: 'Fechar',
      textColorBtn1: AppColor.pantone348C,
      borderColorBtn1: AppColor.pantone348C,
      backgroundColorBtn1: Colors.transparent,
      onPressedBtn1: () {
        Get.offAndToNamed(RoutesApp.CHECKIN);
      },
      titleButton2: 'Ver histórico',
      textColorBtn2: Colors.white,
      backgroundColorBtn2: AppColor.pantone348C,
      borderColorBtn2: AppColor.pantone348C,
      onPressedBtn2: () {
        Navigator.of(Get.context!).pop();
        Get.toNamed(RoutesApp.HISTORICO);
      },
    );
  }

  scheduleCheckInFinal() async {
    final int epochHour =
        DateTime.now().add(Duration(hours: 8)).millisecondsSinceEpoch ~/ 1000;

    await NotificationService.showScheduledNotification(
      title: 'Não esqueça de marcar seu check-in.',
      body: 'Acesse o app e realize seu check-in',
      payload: RoutesApp.TABS_MENU_COLLABORATOR,
      delay: Duration(milliseconds: epochHour),
    );
  }

  showPopupTermsCheckIn() async {
    await PopupAppComponent.show(
      Get.context!,
      titleText: 'Como tratamos seus dados',
      contentText: """
    O Colabora não compartilha dados de saúde com gestores, coordenação ou RH.\n
    Seu objetivo é promover comunicação, engajamento, aprendizado e bem-estar.\n
    Não há pré-diagnóstico. Qualquer avaliação é feita exclusivamente por psicólogo, apenas se o colaborador desejar.\n
    Todas as informações são tratadas com sigilo, segurança e boas práticas de proteção de dados.\n
    O Colabora não influencia promoções, advertências ou desligamentos.
    """,
      titleButton: 'Estou ciente',
      onPressedConfirm: () {},
    );
  }

  addScheduleCheckIn() async {
    final now = DateTime.now();

    final start = DateTime(now.year, now.month, now.day, 8);

    final end = DateTime(now.year, now.month, now.day, 17);

    final Event event = Event(
      title: 'Hora do Check-in - Colabora Unimed',
      description: 'Está na hora de marcar seu check-in no app colabora.',
      location: 'App Colabora',
      startDate: start,
      endDate: end,
      recurrence: Recurrence(frequency: Frequency.daily),
      allDay: false,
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

  Future<void> requestReview() async {
    if (await inAppReview.isAvailable()) {
      inAppReview.requestReview();
    }
  }
}
