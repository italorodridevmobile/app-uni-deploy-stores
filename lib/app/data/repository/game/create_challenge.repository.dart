import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:get/get.dart';

import '../../models/game/challenge_monthly.model.dart';

class CreateChallengeRepository {
  final ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getSectors() async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: "/sector/created",
        skipAuthorization: false,
      ),
      logDebug: 'getSectors',
    );
  }

  Future<Response> getCollaborator(String query) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: "/collaborator",
        query: {
          "page": 0,
          "search": query,
        },
        skipAuthorization: false,
      ),
      logDebug: 'getCollaborator',
    );
  }

  Future<Response> getCollaboratorBySector() async {
    String sector = getUser().userSession.value!.sector!;
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: "/collaborator/created",
        query: {
          "sector": sector,
        },
        skipAuthorization: false,
      ),
      logDebug: 'getCollaboratorBySector',
    );
  }

  Future<Response> postChallenge(
    MonthlyChallengeModel challenge,
  ) async {
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: "/challenges/register",
        body: challenge.toJson(),
        skipAuthorization: false,
        millisecondsRequest: 1000
      ),
      logDebug: 'postChallenge',
    );
  }

  Future<Response> putChallenge(
    MonthlyChallengeModel challenge,
  ) async {
    return await AsyncExtension.retry(
      () => api.sendPut(
        router: "/challenges/update/${challenge.id}",
        body: challenge.toJson(),
        skipAuthorization: false,
      ),
      logDebug: 'putChallenge',
    );
  }

  Future<Response> patchSetStatus(
    MonthlyChallengeModel challenge,
  ) async {
    return await AsyncExtension.retry(
      () => api.sendPatch(
        router: "/challenges/${challenge.id}/concluir",
        skipAuthorization: false,
      ),
      logDebug: 'patchSetStatus',
    );
  }

  Future<Response> getChallenge(
    String year,
    String manager,
  ) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: "/challenges/year/$year/manager/$manager",
        skipAuthorization: false,
      ),
      logDebug: 'getChallenge',
    );
  }

  Future<Response> getChallengeUser(
    String userId,
    String year,
  ) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: "/challenges/year/$year/userid/$userId",
        skipAuthorization: false,
      ),
      logDebug: 'getChallengeUser',
    );
  }

  Future<Response> deleteChallenge(
    MonthlyChallengeModel challenge,
  ) async {
    return await AsyncExtension.retry(
      () => api.sendDelete(
        router: "/challenges/delete/${challenge.id}",
        skipAuthorization: false,
      ),
      logDebug: 'deleteChallenge',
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
      logDebug: 'getMonthlyChallenges',
    );
  }

  Future<Response> startChallenge(
    MonthlyChallengeModel challenge,
  ) async {
    return await AsyncExtension.retry(
      () => api.sendPatch(
        router: "/challenges/${challenge.id}/concluir",
        skipAuthorization: false,
      ),
      logDebug: 'startChallenge',
    );
  }
}