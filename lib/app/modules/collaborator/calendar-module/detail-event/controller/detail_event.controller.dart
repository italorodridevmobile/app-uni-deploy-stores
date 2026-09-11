import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';

class DetailEventController extends GetxController {
  addMyCalendar(MediaModel data) async {
    final date = DateTime.parse(data.time.toString());

    final startDate = DateTime(
      date.year,
      date.month,
      date.day,
      8,
      0,
    ).subtract(const Duration(days: 1));

    final endDate = DateTime(date.year, date.month, date.day, 17, 0);

    await createScheduleDevice(
      title: getTitle(data),
      description: getDescription(data),
      location: data.time.toString(),
      startDate: startDate,
      endDate: endDate,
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

  String getTitle(MediaModel data) {
    return 'Evento ${data.title} - Unimed JP';
  }

  String getDescription(MediaModel data) {
    return 'Dia da realização do evento será ${DateTimeExtensions.formatDate(data.time.toString(), 'dd/MM/yyyy')}';
  }
}
