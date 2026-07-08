import 'package:device_calendar_plus/device_calendar_plus.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/keys/schedules_keys.dart';
import '../modules/utils/components/alerts/snackbar_app.component.dart';

class CalendarService extends GetxService {
  final DeviceCalendar plugin = DeviceCalendar.instance;

  Future<CalendarService> init() async {
    bool accessGranted = await requestCalendarPermission();
    if (accessGranted) {
      createCalendar(CALENDARIO_MINHA_AGENDA);
    }
    return this;
  }

  Future<bool> requestCalendarPermission() async {
    var status =
        await Permission.calendarFullAccess.status; // ou Permission.calendar

    if (status.isDenied) {
      if (await Permission.calendarFullAccess.request().isGranted) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Future<List<Calendar>> getCalendars() async {
    bool accessGranted = await requestCalendarPermission();
    if (!accessGranted) {
      return [];
    }
    final calendarsResult = await plugin.listCalendars();
    final calendars = calendarsResult.where((el) => el.accountType == 'LOCAL');
    return calendars.toList();
  }

  Future<List<Calendar>> getByName(String nameCalendar) async {
    bool accessGranted = await requestCalendarPermission();
    if (!accessGranted) {
      return [];
    }

    final calendars = await plugin.listCalendars();
    if (calendars.isEmpty) {
      SnackbarAppComponent.show(
        Get.context!,
        text: 'Nenhum calendário disponível no dispositivo',
      );
    }

    final filtered = calendars
        .where((c) => (c.name).toLowerCase() == nameCalendar.toLowerCase())
        .toList();

    return filtered;
  }

  Future createCalendar(String calendarName) async {
    bool accessGranted = await requestCalendarPermission();
    if (!accessGranted) {
      return;
    }

    final calendarsResult = await plugin.listCalendars();
    final calendars = calendarsResult.where((el) => el.name == calendarName);
    if (calendars.isEmpty) {
      plugin
          .createCalendar(name: calendarName)
          .then((data) async {})
          .catchError((error) async {
            await SnackbarAppComponent.show(
              Get.context!,
              text: 'Erro ao criar agenda.',
            );
          });
    }
  }

  Future<List<Event>> getEventsByMonth(
    String calendarName,
    int year,
    int month,
  ) async {
    bool accessGranted = await requestCalendarPermission();
    if (!accessGranted) {
      return [];
    }

    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);

    final eventsResult = await plugin.listEvents(start, end);

    final calendarsResult = await plugin.listCalendars();
    final calendar = calendarsResult.firstWhere(
      (el) => el.name == calendarName,
    );

    return eventsResult.where((el) => el.calendarId == calendar.id).toList();
  }

  Future<List<Event>> getEventsByYear(String calendarName, int year) async {
    bool accessGranted = await requestCalendarPermission();
    if (!accessGranted) {
      return [];
    }

    final start = DateTime(year, 1, 1);
    final end = DateTime(year, 12, 31, 23, 59, 59);

    final eventsResult = await plugin.listEvents(start, end);

    return eventsResult;
  }

  Future<bool> eventExists({
    required String calendarName,
    required String title,
  }) async {
    bool accessGranted = await requestCalendarPermission();
    if (!accessGranted) {
      return false;
    }

    final currentYear = DateTime.now().year;

    for (int year = currentYear; year <= currentYear + 5; year++) {
      List<Event> events = await getEventsByYear(calendarName, year);

      bool exists = events.any((el) => el.title == title);

      if (exists) return true;
    }

    return false;
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  createEventCalendar({
    required String title,
    required String description,
    required String location,
    required DateTime startDate,
    required DateTime endDate,
    required bool isAllDay,
    required String calendarId,
    required Function onSuccess,
    required Function onError,
  }) async {
    bool accessGranted = await requestCalendarPermission();
    if (!accessGranted) {
      return;
    }
    List<Calendar> calendars = await getByName(calendarId);
    if (calendars.isNotEmpty) {
      await plugin
          .createEvent(
            calendarId: calendars.first.id,
            title: title,
            description: description,
            location: location,
            startDate: startDate,
            endDate: endDate,
            isAllDay: isAllDay,
            availability: EventAvailability.free,
          )
          .then((data) async {
            onSuccess();
          })
          .catchError((error) async {
            onError();
          });
    }
  }

  deleteAllCalendars() async {
    bool accessGranted = await requestCalendarPermission();
    if (!accessGranted) {
      return;
    }
    List<Calendar> calendars = await getCalendars();
    List<String> calendarsId = calendars
        .where((el) => el.accountType == 'LOCAL')
        .map((e) => e.id)
        .toList();
    for (var i in calendarsId) {
      await plugin.deleteCalendar(i);
    }
  }

  deleteEvent({required String eventId}) async {
    await plugin
        .deleteEvent(eventId: eventId)
        .then((data) async {
          await SnackbarAppComponent.show(
            Get.context!,
            text: 'Evento excluído com sucesso.',
          );
        })
        .catchError((error) async {
          await SnackbarAppComponent.show(
            Get.context!,
            text: 'Serviço indisponível no momento.',
          );
        });
  }
}
