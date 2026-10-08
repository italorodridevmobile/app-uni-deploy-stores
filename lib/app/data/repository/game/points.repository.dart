import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:get/get.dart';

import '../../../services/authentication.service.dart';

class PointsRepository {
  final ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getPurchaseByUserId() async {
    String userId = getUser().userSession.value!.userId;
    final res = await AsyncExtension.retry(
      () => api.sendGet(router: '/purchases/user/$userId'),
      logDebug: 'purchasesByUserId',
    );
    return res;
  }

  /// Histórico de pontos do usuário logado ou, quando informado, de outro
  /// colaborador (ex.: ao abrir um card do ranking).
  Future<Response> getHistoricPointsByUser({
    required int page,
    required int size,
    bool skipLoading = false,
    String? userId,
  }) async {
    final id = userId ?? getUser().userSession.value!.userId;
    final res = await AsyncExtension.retry(
      () => api.sendGet(
        router: '/api/users/$id/coins/transactions',
        query: {'page': '$page', 'size': '$size'},
        skipLoading: skipLoading,
      ),
      logDebug: 'getHistoricPointsByUser',
    );
    return res;
  }
}
