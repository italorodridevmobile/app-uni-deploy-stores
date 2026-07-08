import 'package:app_colabora_unimedjp/app/modules/game/attendance/controller/attendance.controller.dart';
import 'package:get/get.dart';

class AttendanceBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AttendanceController>(() => AttendanceController());
  }
}
