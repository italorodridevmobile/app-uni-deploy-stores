import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:get/get.dart';

import '../../models/game/challenge_monthly.model.dart';

class MonthlyChallengeRepository {
  final ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }
  
  Future<Response> getPermissionsManager() async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: "/leader-panel/list-permissions/$userId",
        skipAuthorization: false,
      ),
      logDebug: 'getPermissionsManager',
    );
  }

  Future<Response> getMonthlyChallenges() async {
    String userId = getUser().userSession.value!.userId;
    int year = DateTime.now().year;
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: "/challenges/year/$year/userid/$userId",
        skipAuthorization: false,
      ),
      logDebug: 'getChallenges',
    );
  }

  Future<Response> startChallenge(MonthlyChallengeModel challenge) async {
    return await AsyncExtension.retry(
      () => api.sendPatch(
        router: "challenges/${challenge.id}/concluir",
        skipAuthorization: false,
      ),
      logDebug: 'startChallenge',
    );
  }
}
