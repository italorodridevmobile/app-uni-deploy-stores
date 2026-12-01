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

  /// Stories (posts) de uma categoria, paginados e mais recentes primeiro.
  /// Retorna um PageResponse: { content, totalPages, totalElements, size, number }.
  Future<Response> getStories({
    required String category,
    int page = 0,
    int size = 10,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/media/stories/page',
        query: {'category': category, 'page': '$page', 'size': '$size'},
        skipLoading: true,
      ),
      logDebug: 'getStories',
    );
  }

  Future<Response> getCategories() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/media/categories', skipLoading: true),
      logDebug: 'getCategories',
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

  Future<Response> postWatchMedia({required int id}) async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: '/media/$id/watch',
        body: {"userId": userId},
        skipLoading: true,
      ),
      logDebug: 'addPointsWatchMovie',
    );
  }
}
