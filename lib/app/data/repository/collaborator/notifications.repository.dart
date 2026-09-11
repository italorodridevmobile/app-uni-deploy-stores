import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';
import '../../provider/api.provider.dart';

class NotificationsRepository {
  ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getNotifications() async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/notification/list/push',
        query: {'userId': userId},
      ),
      logDebug: 'getNotifications',
    );
  }
}
