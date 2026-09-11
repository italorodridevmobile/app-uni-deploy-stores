import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../provider/api.provider.dart';

class FaqRepository {
  ApiProvider api = ApiProvider();

  Future<Response> getFaq() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/questions/list-faq'),
      logDebug: 'getFaq',
    );
  }
}
