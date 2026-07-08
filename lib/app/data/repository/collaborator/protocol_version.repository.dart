import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../provider/api.provider.dart';

class ProtocolVersionRepository {
  final ApiProvider api = ApiProvider();

  Future<Response> getVersionCode(String versionCode) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: "/protocol-version/$versionCode",
        skipAuthorization: true,
      ),
    );
  }
}
