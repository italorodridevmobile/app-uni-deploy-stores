import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:app_colabora_unimedjp/app/services/profile.service.dart';
import 'package:get/get.dart';

import '../../../services/coins.service.dart';
import '../../models/collaborator/profile.model.dart';
import '../../models/game/reward.model.dart';

class RewardRepository {
  final ApiProvider api = ApiProvider();
  final CoinsService coinsService = Get.find<CoinsService>();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  ProfileService getDataProfile() {
    return Get.find<ProfileService>();
  }

  Future<Response> getProducts() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/products/all'),
      logDebug: 'getProducts',
    );
  }

  Future<Response> postProducts(data) async {
    return await AsyncExtension.retry(
      () => api.sendPost(router: '/products', body: data),
      logDebug: 'postProducts',
    );
  }

  Future<Response> postRequestProducts(RewardModel data) async {
    ProfileModel dataProfile = getDataProfile().dataProfile.value!;
    final res = await AsyncExtension.retry(
      () => api.sendPost(
        router: '/purchases',
        body: {
          "name": dataProfile.nomeUsuario,
          "sector": dataProfile.setorNome,
          "productId": data.id,
          "quantity": 1,
        },
      ),
      logDebug: 'postRequestProducts',
    );
    await coinsService.loadCoins();
    return res;
  }
}
