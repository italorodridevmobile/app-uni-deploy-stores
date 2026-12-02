import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../models/auth/authentication.model.dart';
import '../../provider/api.provider.dart';

class LoginRepository {
  final ApiProvider api = ApiProvider();

  Future<Response> authenticate(AuthenticationModel authenticationModel) async {
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: "/token/login",
        body: authenticationModel.toJson(),
        skipAuthorization: true,
      ),
      logDebug: 'authenticate',
    );
  }

  Future<Response> authenticateCoop(
    AuthenticationModel authenticationModel,
  ) async {
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: "/login/cooperado",
        body: authenticationModel.toJson(),
        skipAuthorization: true,
      ),
      logDebug: 'authenticateCooperado',
    );
  }

  Future<Response> changeCooperadoPassword({
    required String username,
    required String currentPassword,
    required String newPassword,
  }) async {
    return await api.sendPut(
      router: "/profile/cooperado/$username",
      body: {
        "currentPassword": currentPassword,
        "newPassword": newPassword,
      },
      skipLoading: true,
    );
  }

  Future<Response> reportProblem({
    required String username,
    String? contact,
    required String description,
    String? platform,
    String? appVersion,
  }) async {
    return await api.sendPost(
      router: "/reports",
      body: {
        "username": username,
        "contact": contact,
        "description": description,
        "platform": platform,
        "appVersion": appVersion,
      },
      skipAuthorization: true,
      skipLoading: true,
    );
  }

  Future<Response> logout() async {
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: "/token/logout",
        body: {},
        skipAuthorization: false,
        skipLoading: true,
      ),
      logDebug: 'logout',
    );
  }
}
