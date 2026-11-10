import 'dart:io';

import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter_crise/components/alert-dialog-popup.component.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../data/keys/schedules_keys.dart';
import '../../../../data/models/collaborator/vaccine.model.dart';
import '../../../../data/repository/collaborator/vaccines.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../services/calendar.service.dart';
import '../../../utils/components/alerts/calendar_privacy_notice.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/extensions/date_time_extensions.dart';

class VacinnesController extends GetxController {
  VaccinesRepository repo = VaccinesRepository();
  final Rx<String?> errorMessageLoadVaccines = Rx(null);
  final RxList<VaccineModel> vaccines = <VaccineModel>[].obs;
  final CalendarService calendarService = Get.find<CalendarService>();

  @override
  void onReady() {
    getVaccines();
    super.onReady();
  }

  Future<void> getVaccines() async {
    try {
      Response res = await repo.getVaccines();

      await AuthStatusCode.getStatus(
        res,
        (message) {
          List<VaccineModel> newVaccines = [];

          for (var elem in res.body) {
            newVaccines.add(VaccineModel.fromMap(elem));
          }

          vaccines.assignAll(newVaccines);

          errorMessageLoadVaccines.value = null;
        },
        (error) {
          errorMessageLoadVaccines.value = error;
        },
      );
    } catch (e, stacktrace) {
      errorMessageLoadVaccines.value =
          "Ocorreu um erro inesperado ao tentar carregar suas vacinas";
    }
  }

  eventExists(VaccineModel data) {
    return calendarService.eventExists(
      calendarName: CALENDARIO_MINHA_AGENDA,
      title: getTitle(data),
    );
  }

  scheduleDoseCalendar(VaccineModel data) async {
    await showCalendarPrivacyNotice(onConfirm: () => addMyCalendar(data));
  }

  addMyCalendar(VaccineModel data) {
    createScheduleDevice(
      title: getTitle(data),
      description: getDescription(data),
      location: 'Entrar em contato com a Medicina Ocupacional, Ramal 8629',
      startDate: DateTimeExtensions.parseDate(
        date: DateTimeExtensions.formatDate(
          data.getNextDoseDate().toString(),
          'dd-MM-yyyy',
        ),
        hours: 8,
        minutes: 0,
        separator: '-',
      ).subtract(const Duration(days: 1)),
      endDate: DateTimeExtensions.parseDate(
        date: DateTimeExtensions.formatDate(
          data.getNextDoseDate().toString(),
          'dd-MM-yyyy',
        ),
        hours: 17,
        minutes: 0,
        separator: '-',
      ),
    );
  }

  createScheduleDevice({
    required String title,
    required String description,
    required String location,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final Event event = Event(
      title: title,
      description: description,
      location: location,
      startDate: startDate,
      endDate: endDate,
    );
    Add2Calendar.addEvent2Cal(event)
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

  // Sem nome da vacina/dose: a agenda do aparelho pode sincronizar com outras
  // contas. A data da próxima dose mantém o título único por lembrete.
  String getTitle(VaccineModel data) {
    final nextDose = DateTimeExtensions.formatDate(
      data.getNextDoseDate().toString(),
      'dd/MM/yyyy',
    );
    return 'Lembrete – Medicina Ocupacional - $nextDose';
  }

  String getDescription(VaccineModel data) {
    return 'Em caso de dúvidas, entre em contato com a Medicina Ocupacional, ramal 8629.';
  }

  showInfoCardVaccines() async {
    await AlertDialogPopupsComponent.show(
      Get.context!,
      imageUrl: '',
      titleText: 'Deseja enviar seu cartão de vacinação?',
      contentText:
          'Mantenha seu cartão de vacinação atualizado. Envie uma foto do seu cartão pelo nosso WhatsApp e nossa equipe irá realizar a atualização.\n\n'
          'A foto do seu cartão será usada exclusivamente pela equipe do SSO para atualizar seu histórico vacinal, conforme nossos Termos de Uso e Privacidade (disponíveis no menu do app).',
      confirmText: 'Enviar pelo WhatsApp',
      colorPrimary: AppColor.pantone348C,
      colorText: AppColor.pantone7722C,
      fontSizeTitle: 26,
      onPressedCancel: () {},
      onPressedConfirm: () {
        callWhatsapp('+558394448736');
      },
    );
  }

  Future<void> callWhatsapp(String contact) async {
    final message =
        'Olá, Tomei uma nova vacina e gostaria de enviar meu cartão de vacinação atualizado.';

    final androidUrl =
        'whatsapp://send?phone=$contact&text=${Uri.encodeComponent(message)}';

    final iosUrl =
        'https://wa.me/$contact?text=${Uri.encodeComponent(message)}';

    try {
      if (Platform.isIOS) {
        await launchUrl(Uri.parse(iosUrl));
      } else {
        await launchUrl(Uri.parse(androidUrl));
      }
    } catch (_) {}
  }
}
