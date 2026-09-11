import 'package:app_colabora_unimedjp/app/data/models/game/conquest_user.model.dart';
import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:get/get.dart';

import '../../../services/authentication.service.dart';

class ConquestRepository {
  ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getConquest() async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/user-certificate/list-user?userId=$userId'),
      logDebug: 'getConquest',
    );
  }

  Future<Response> postConquestToUser(ConquestUserModel data) async {
    String userId = getUser().userSession.value!.userId;
    data.userId = userId;

    return await AsyncExtension.retry(
      () => api.sendPost(
        router: '/user-certificate/register/by-user',
        body: data.toJson(),
        millisecondsRequest: 1000
      ),
      logDebug: 'getConquest',
    );
  }

  Future<Response> deleteConquest({required int id}) async {
    return await AsyncExtension.retry(
      () => api.sendDelete(router: '/user-certificate/delete/$id'),
      logDebug: 'deleteConquest',
    );
  }
}
