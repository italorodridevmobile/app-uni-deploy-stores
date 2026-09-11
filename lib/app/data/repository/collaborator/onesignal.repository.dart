import 'dart:io';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../environments/environment.prod.dart';
import '../../provider/api.provider.dart';

class OneSignalRepository {
  ApiProvider api = ApiProvider();

  Future<Response> postSubscribeOneSignal({
    required String externalId,
    String? phoneNumber,
    String? email,
    String? pushToken, 
  }) async {
    const baseUrl = EnvironmentProd.ONE_SIGNAL_API_URL;
    const appId = EnvironmentProd.APP_ID_ONE_SIGNAL;
    const apiKey = EnvironmentProd.API_KEY_ONE_SIGNAL;
    final List<Map<String, String>> subscriptions = [];

    const headers = {
      "Authorization": "Basic $apiKey",
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      subscriptions.add({'type': 'SMS', 'token': phoneNumber});
    }

    if (email != null && email.isNotEmpty) {
      subscriptions.add({'type': 'Email', 'token': email});
    }

    if (pushToken != null && pushToken.isNotEmpty) {
      if (Platform.isIOS) {
        subscriptions.add({'type': 'iOSPush', 'token': pushToken});
      } else {
        subscriptions.add({'type': 'AndroidPush', 'token': pushToken});
      }
    }

    final payload = {
      'app_id': appId,
      'identity': {'external_id': externalId},
      'subscriptions': subscriptions,
    };

    return await AsyncExtension.retry(
      () => api.sendPostExternal(
        router: '$baseUrl/apps/$appId/users',
        headers: headers,
        body: payload,
      ),
      logDebug: 'postSubscribeOneSignal',
    );
  }
}
