import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';

class RankingRepository {
  final ApiProvider api = ApiProvider();

  Future<Response> getRanking({
    int page = 0,
    int size = 20,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/ranking',
        query: {'page': '$page', 'size': '$size'},
        skipLoading: skipLoading,
      ),
      logDebug: 'getRanking',
    );
  }

  Future<Response> getRankingBySector(
    String sector, {
    int page = 0,
    int size = 20,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/ranking/sector/$sector',
        query: {'page': '$page', 'size': '$size'},
        skipLoading: skipLoading,
      ),
      logDebug: 'getRankingBySector',
    );
  }

  Future<Response> getSectors({
    int page = 0,
    int size = 20,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/ranking/sector',
        query: {'page': '$page', 'size': '$size'},
        skipLoading: skipLoading,
      ),
      logDebug: 'getSectors',
    );
  }
}
