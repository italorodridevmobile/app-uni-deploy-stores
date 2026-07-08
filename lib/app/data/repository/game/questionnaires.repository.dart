import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:app_colabora_unimedjp/app/services/coins.service.dart';
import 'package:get/get.dart';

import '../../models/auth/user_id.model.dart';
import '../../models/game/mark_question.model.dart';

class QuestionnairesRepository {
  final ApiProvider api = ApiProvider();
  final CoinsService coinsService = Get.find<CoinsService>();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getHeaderQuestionnaires() async {
    String user = getUser().userSession.value!.userId;

    return await AsyncExtension.retry(
      () => api.sendGet(router: "/questionnaire/types/$user"),
      logDebug: 'getHeaderQuestionnaires',
    );
  }

  Future<Response> initQuestionnaire(int idQuestionnaire) async {
    var body = UserIdModel(userId: getUser().userSession.value!.userId);

    return await AsyncExtension.retry(
      () => api.sendPost(
        router: "/questionnaire/init/$idQuestionnaire",
        body: body.toMap(),
      ),
      logDebug: 'initQuestionnaire',
    );
  }

  Future<Response> selectOption(int idQuestion, int optionId) async {
    var body = MarkQuestionModel(
      userId: getUser().userSession.value!.userId,
      optionId: optionId,
    );

    return await AsyncExtension.retry(
      () => api.sendPatch(
        router: "/questionnaire/mark-question/$idQuestion",
        body: body.toMap(),
      ),
      logDebug: 'selectOption',
    );
  }

  Future<Response> selectOptionAndFinalize(int idQuestion, int optionId) async {
    var body = MarkQuestionModel(
      userId: getUser().userSession.value!.userId,
      optionId: optionId,
    );

    var response = await AsyncExtension.retry(
      () => api.sendPatch(
        router: "/questionnaire/mark-and-finalize/$idQuestion",
        body: body.toMap(),
      ),
      logDebug: 'selectOptionAndFinalize',
    );

    if (response.statusCode != null) {
      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        coinsService.loadCoins();
      }
    }

    return response;
  }
}
