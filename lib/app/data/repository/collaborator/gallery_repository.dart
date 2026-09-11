import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';
import '../../provider/api.provider.dart';

class GalleryRepository {
  final ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getGallery(int page) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/gallery', query: {"page": page.toString()}),
      logDebug: 'getGallery',
    );
  }

  Future<Response> getGalleryHome() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/gallery/home', skipLoading: true),
      logDebug: 'getGallerysHome',
    );
  }

  Future<Response> getGalleryById(int id) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/gallery/$id'),
      logDebug: 'getGalleryById',
    );
  }

  Future<Response> postWatchGallery({required int id}) async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: '/gallery/$id/watch',
        body: {"userId": userId},
        skipLoading: true,
      ),
      logDebug: 'addPointsWatchGallery',
    );
  }
}
