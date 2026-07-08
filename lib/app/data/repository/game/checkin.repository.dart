import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';
import '../../../services/coins.service.dart';
import '../../models/game/checkin.model.dart';
import '../../provider/api.provider.dart';

class CheckInRepository {
  final ApiProvider api = ApiProvider();
  final CoinsService coinsService = Get.find<CoinsService>();

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  Future<Response> getCheckInsDay() async {
    final String userId = getUser().userSession.value!.userId;
    final String currentDate = getTodayDate();

    final res = await AsyncExtension.retry(
      () => api.sendGet(
        router: '/checkin/checkins-day',
        query: {'user_id': userId, 'date': currentDate},
      ),
      logDebug: 'getCheckInsDay',
    );

    await coinsService.loadCoins();
    return res;
  }

  Future<Response> postCheckIn(CheckInModel data) async {
    final String userId = getUser().userSession.value!.userId;

    final body = {
      "userId": userId,
      "type": data.type,
      "emotionalStatus": data.emotionalStatus,
      "physicalStatus": data.physicalStatus,
    };

    final res = await AsyncExtension.retry(
      () => api.sendPost(router: '/checkin/created', body: body),
      logDebug: 'postCheckIn',
    );

    await coinsService.loadCoins();
    return res;
  }

  String getTodayDate() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }
}
