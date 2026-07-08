import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../provider/api.provider.dart';

class GalleryRepository {
  final ApiProvider api = ApiProvider();

  Future<Response> getGallery(int page) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/gallery',
        query: {
          "page": page.toString()
        }  
      ),
      logDebug: 'getGallery',
    );
  }

  Future<Response> getGalleryHome() async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/gallery/home',
        skipLoading: true,
      ),
      logDebug: 'getGallerysHome',
    );
  }

  Future<Response> getGalleryById(int id) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/gallery/$id'),
      logDebug: 'getGalleryById',
    );
  }
}