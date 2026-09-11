import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:get/get.dart';

import '../../../services/authentication.service.dart';

class NoticeRepository {
  final ApiProvider api = ApiProvider();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getNotice(int page) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/notice', query: {"page": page.toString()}),
      logDebug: 'getNotices',
    );
  }

  Future<Response> getNoticeHome() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/notice/home', skipLoading: true),
      logDebug: 'getNoticesHome',
    );
  }

  Future<Response> getNoticeById(int id) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/notice/$id'),
      logDebug: 'getNoticesById',
    );
  }

  Future<Response> postWatchNotice({required int id}) async {
    String userId = getUser().userSession.value!.userId;
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: '/notice/$id/watch',
        body: {"userId": userId},
        skipLoading: true,
      ),
      logDebug: 'addPointsWatchGallery',
    );
  }
}
