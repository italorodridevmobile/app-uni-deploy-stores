import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';
import '../../provider/api.provider.dart';

class HistoricRepository {
  final ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getHistoric({required int month}) async {
    String userId = getUser().userSession.value!.userId;

    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/checkin/history',
        query: {'user_id': userId.toString(), 'month': month.toString()},
      ),
      logDebug: 'getHistoric',
    );
  }
}
