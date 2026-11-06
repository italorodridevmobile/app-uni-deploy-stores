import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../provider/api.provider.dart';

class ShareAppRepository {
  final ApiProvider api = ApiProvider();

  Future<Response> postShareApp({required String matriculate}) async {
    return await api.sendPost(
      router: '/share-app',
      body: {"matriculate": matriculate},
    );
  }

  Future<Response> postValidateShare({required String referralCode}) async {
    return await api.sendPost(
      router: '/share-app/validate',
      body: {"referralCode": referralCode},
    );
  }

  Future<Response> getMyShares() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/share-app/mine'),
      logDebug: 'getMyShares',
    );
  }
}
