import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';

class FoodDonationsRepository {
  ApiProvider api = ApiProvider();

  Future<Response> getCampaigns({
    required int page,
    int size = 10,
    String? search,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/food-donations/campaigns',
        query: {
          'page': '$page',
          'size': '$size',
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
        skipLoading: skipLoading,
      ),
    );
  }

  Future<Response> getCampaign(int id) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/food-donations/campaigns/$id'),
    );
  }

  Future<Response> getCampaignVariants(int campaignId, {int? foodItemId}) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/food-donations/campaigns/$campaignId/variants',
        query: {if (foodItemId != null) 'foodItemId': '$foodItemId'},
      ),
    );
  }

  Future<Response> lookupBarcode(String barcode, int campaignId) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/food-donations/barcodes/${Uri.encodeComponent(barcode)}',
        query: {'campaignId': '$campaignId'},
      ),
    );
  }

  /// O [idempotencyKey] é o mesmo em todas as tentativas de uma doação: se a
  /// resposta se perder e o usuário reenviar, o backend devolve a mesma doação.
  Future<Response> donate({
    required int campaignId,
    required String idempotencyKey,
    required Map<String, dynamic> data,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: '/food-donations/campaigns/$campaignId/donations',
        body: data,
        extraHeaders: {'Idempotency-Key': idempotencyKey},
      ),
    );
  }

  Future<Response> getMyDonations({
    required int page,
    int size = 10,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/food-donations/donations/my',
        query: {'page': '$page', 'size': '$size'},
        skipLoading: skipLoading,
      ),
    );
  }

  Future<Response> getDonation(int id) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/food-donations/donations/$id'),
    );
  }

  Future<Response> cancelDonation(int id) async {
    return await AsyncExtension.retry(
      () => api.sendPatch(router: '/food-donations/donations/$id/cancel'),
    );
  }

  Future<Response> getPointsSummary() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/food-donations/points', skipLoading: true),
    );
  }
}
