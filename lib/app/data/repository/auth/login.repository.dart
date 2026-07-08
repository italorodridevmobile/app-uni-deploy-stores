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

  Future<Response> authenticateCooperado(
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

  Future<Response> logout() async {
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: "/token/logout",
        body: {},
        skipAuthorization: false,
      ),
      logDebug: 'logout',
    );
  }
}
