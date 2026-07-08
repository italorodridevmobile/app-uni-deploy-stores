import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:get/get.dart';

import '../../../services/authentication.service.dart';
import '../../../services/profile.service.dart';
import '../../models/auth/ticket.model.dart';

class UpdateRepository {
  ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  ProfileService getDataProfile() {
    return Get.find<ProfileService>();
  }

  Future<Response> getDataCEP(String cep) async {
    return await AsyncExtension.retry(
      () => api.sendGetExternal(
        router: "https://brasilapi.com.br/api/cep/v1/$cep",
      ),
      logDebug: 'getDataCEP',
    );
  }

  Future<Response> postTicket({required TicketModel data}) async {
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: '/ticket/create',
        body: data.toJson(),
        millisecondsRequest: 1000,
      ),
      logDebug: 'getProfile',
    );
  }
}
