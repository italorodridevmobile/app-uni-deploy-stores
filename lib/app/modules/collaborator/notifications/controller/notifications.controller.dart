import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/notification.model.dart';
import '../../../../data/repository/collaborator/notifications.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../services/authentication.service.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';

class NotificationsController extends GetxController {
  NotificationsRepository repo = NotificationsRepository();
  ValueNotifier<List<NotificationModel>> listNotifications = ValueNotifier([]);
  ValueNotifier<List<NotificationModel>> listNotificationsFilter =
      ValueNotifier([]);

  @override
  void onReady() {
    getNotifications();
    super.onReady();
  }

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  getNotifications() async {
    Response res = await repo.getNotifications();
    await AuthStatusCode.getStatus(
      res,
      (success) {
        List<NotificationModel> list = [];
        if (res.body != null) {
          for (var i in res.body['content']) {
            NotificationModel data = NotificationModel.fromJson(i);
            list.add(data);
          }
          listNotifications.value = list;
          filterNotificationsUser();
        }
      },
      (error) async {
        await SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  filterNotificationsUser() {
    String userId = getUser().userSession.value!.userId;
    List<NotificationModel> filtered = filterBySegmentId(
      listNotifications.value,
      userId,
    );
    listNotificationsFilter.value = filtered;
  }

  filterGeneralNotifications() {
    List<NotificationModel> filtered = filterByGeneral(listNotifications.value);
    listNotificationsFilter.value = filtered;
  }

  List<NotificationModel> filterBySegmentId(
    List<NotificationModel> notifications,
    String segmentId,
  ) {
    final result = notifications
        .where((notification) => notification.segments.contains(segmentId))
        .toList();

    result.sort((a, b) => b.date.compareTo(a.date));

    return result;
  }

  List<NotificationModel> filterByGeneral(
    List<NotificationModel> notifications,
  ) {
    final result = notifications
        .where((notification) => notification.segments.isEmpty)
        .toList();

    result.sort((a, b) => b.date.compareTo(a.date));

    return result;
  }
}
