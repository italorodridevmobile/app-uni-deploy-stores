
import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/async_extensions.dart';
import 'package:get/get.dart';

class NoticeRepository {
  final ApiProvider api = ApiProvider();

  Future<Response> getNotice(int page) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/notice',
        query: {
          "page": page.toString()
        },
      ),
      logDebug: 'getNotices',
    );
  }

  
  Future<Response> getNoticeHome() async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/notice/home',
        skipLoading: true,
      ),
      logDebug: 'getNoticesHome',
    );
  }

  Future<Response> getNoticeById(int id) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/notice/$id'),
      logDebug: 'getNoticesById',
    );
  }
}