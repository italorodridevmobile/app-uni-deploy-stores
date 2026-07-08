import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';

class RankingRepository {
  final ApiProvider api = ApiProvider();

  Future<Response> getRanking() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/ranking'),
      logDebug: 'getRanking',
    );
  }

  Future<Response> getRankingBySector(String sector) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/ranking/sector/$sector'),
      logDebug: 'getRankingBySector',
    );
  }

  Future<Response> getSectors() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/ranking/sector'),
      logDebug: 'getSectors',
    );
  }
}
