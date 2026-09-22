import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';
import '../../provider/api.provider.dart';

class UniClubRepository {
  ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getEnterprises() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/enterprise-club/all'),
      logDebug: 'getEnterprises',
    );
  }
}
