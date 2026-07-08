import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';
import '../../provider/api.provider.dart';

class LibraryRepository {
  ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getAllMedias({required String type}) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/media/all', 
        query: {"type": type},
        skipLoading: true,
      ),
      logDebug: 'getAllMedias',
    );
  }

  Future<Response> getProjects({required String type}) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/media/all', 
        query: {"type": type},
        skipLoading: true,
      ),
      logDebug: 'getAllMedias',
    );
  }

  Future<Response> getMediasCategory({
    required String category,
    required String type,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/media/all',
        query: {"type": type, "category": category},
        skipLoading: true,
      ),
      logDebug: 'getMediasCategory',
    );
  }

  Future<Response> getCalendarDays({
    required String category,
    required String type,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/media/all',
        query: {"type": type, "category": category},
        skipLoading: false,
      ),
      logDebug: 'getMediasCategory',
    );
  }
}
