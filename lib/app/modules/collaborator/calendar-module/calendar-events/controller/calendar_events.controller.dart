import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../data/repository/collaborator/library.repository.dart';
import '../../../../../data/utils/statuscode_validator.dart';
import '../../../../utils/extensions/date_time_extensions.dart';
import '../../../library-module/library/enums/type_midia_enum.dart';
import '../enums/events_calendar.enum.dart';

class CalendarEventsController extends GetxController {
  LibraryRepository repo = LibraryRepository();
  ValueNotifier<List<MediaModel>> listEvents = ValueNotifier([]);
  ValueNotifier<List<MediaModel>> listEventsFilter = ValueNotifier([]);
  ValueNotifier<String> selectedDate = ValueNotifier('');
  RxBool isLoading = false.obs;

  @override
  void onReady() async {
    await getCalendarEvents(null);
    super.onReady();
  }

  Future<void> getCalendarEvents(String? newCategory) async {
    listEvents.value = [];
    listEventsFilter.value = [];
    try {
      setLoading(true);
      final res = await repo.getCalendarDays(
        category: newCategory ?? EventsCalendarEnum.CALENDARIO_PAGAMENTO,
        type: TypeLibraryEnum.calendar,
      );

      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            final list = (res.body as List)
                .map((i) => MediaModel.fromJson(i))
                .toList();

            listEvents.value = list;
            filterDate(DateTime.now().toIso8601String());
            setLoading(false);
          }
        },
        (error) async {
          setLoading(false);
          throw Exception(error);
        },
      );
    } catch (e) {
      setLoading(false);
      rethrow;
    }
  }

  filterDate(String date) {
    setLoading(true);
    listEventsFilter.value = [];
    listEventsFilter.value = listEvents.value
        .where(
          (el) =>
              DateTimeExtensions.formatDate(el.time.toString(), 'dd/MM/yyyy') ==
              DateTimeExtensions.formatDate(date, 'dd/MM/yyyy'),
        )
        .toList();
    setLoading(false);
  }

  setLoading(bool value) {
    isLoading.value = value;
  }
}
