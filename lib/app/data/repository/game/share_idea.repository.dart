import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:app_colabora_unimedjp/app/services/profile.service.dart';
import 'package:get/get.dart';

import '../../../services/authentication.service.dart';

class ShareIdeaRepository {
  final ProfileService profileService = Get.find<ProfileService>();
  final ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> postShareIdea({
    required String message,
    required bool anonymous,
  }) async {
    String userId = getUser().userSession.value!.userId;
    var data = profileService.dataProfile.value;

    final body = {
      "anonymous": anonymous,
      "message": message,
      "sector": data?.setorNome,
      "photo": data?.photo,
      "name": data?.nomeUsuario,
      "userId": userId,
    };

    return await AsyncExtension.retry(
      () => api.sendPost(router: '/idea/register', body: body),
      logDebug: 'postShareIdea',
    );
  }
}
