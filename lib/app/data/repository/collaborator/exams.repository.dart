import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';

class ExamsRepository {
  ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getExams() async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/exams/$userId'),
      logDebug: 'getExams',
    );
  }
}
