import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';

class CoinsRepository {
  final ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> initBalance(String userId) async {

    return await AsyncExtension.retry(
      () => api.sendPost(router: "/users/created", body: {"userId": userId}),
      logDebug: 'initBalance',
    );
  }

  Future<Response> getCoins() async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/users/$userId'),
      logDebug: 'getCoins',
    );
  }
}
