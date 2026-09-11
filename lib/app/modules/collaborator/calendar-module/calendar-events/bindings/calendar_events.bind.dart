import 'package:get/get.dart';

import '../controller/calendar_events.controller.dart';


class CalendarEventsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CalendarEventsController>(() => CalendarEventsController());
  }
}
