import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';
import '../../../services/profile.service.dart';
import '../../models/collaborator/profile.model.dart';
import '../../provider/api.provider.dart';

class ProfileRepository {
  final ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  ProfileService getDataProfile() {
    return Get.find<ProfileService>();
  }

  Future<Response> getBirthdays() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/profile/birthdays', skipLoading: true),
      logDebug: 'getBirthdays',
    );
  }

  Future<Response> getProfile() async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/profile?codsUser=$userId'),
      logDebug: 'getProfile',
    );
  }

  Future<Uint8List?> getProfilePhoto() async {
    String userId = getUser().userSession.value!.userId;
    return await api.sendGetBytes(router: '/profile/$userId/photo');
  }

  Future<Response> getProfileCoop() async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/profile/cooperado/$userId'),
      logDebug: 'getProfileCoop',
    );
  }

  Future<Response> getCurrentTicket() async {
    ProfileModel dataProfile = getDataProfile().dataProfile.value!;
    return await AsyncExtension.retry(
      () => api.sendGet(
        skipLoading: true,
        router:
            '/ticket/userIdentify/${dataProfile.matricula}/status/CONCLUIDO',
      ),
      logDebug: 'postExistTicket',
    );
  }
}
