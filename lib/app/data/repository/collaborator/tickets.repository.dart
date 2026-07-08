import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';
import '../../../services/profile.service.dart';
import '../../models/collaborator/profile.model.dart';
import '../../provider/api.provider.dart';

class TicketsRepository {
  ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  ProfileService getDataProfile() {
    return Get.find<ProfileService>();
  }

  Future<Response> getTicketsUser(String status) async {
    ProfileModel dataProfile = getDataProfile().dataProfile.value!;

    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/ticket/userIdentify/${dataProfile.matricula}/status/$status',
      ),
      logDebug: 'postExistTicket',
    );
  }
}
