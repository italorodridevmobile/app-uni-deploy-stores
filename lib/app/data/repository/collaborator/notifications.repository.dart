import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../../services/authentication.service.dart';
import '../../provider/api.provider.dart';

class NotificationsRepository {
  ApiProvider api = ApiProvider();

  /// Valor de `userId` que faz o backend devolver só as notificações gerais.
  static const String allUsers = 'ALL';

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  /// Notificações PUSH paginadas por mês.
  ///
  /// - [general] `false`: apenas as endereçadas ao colaborador logado;
  /// - [general] `true`: apenas as gerais (sem destinatário específico).
  ///
  /// [month] no formato `yyyy-MM`.
  Future<Response> getNotifications({
    required bool general,
    required String month,
    int page = 0,
    int size = 20,
  }) async {
    final String userId = general
        ? allUsers
        : getUser().userSession.value!.userId;

    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/notification/list/push',
        query: {
          'userId': userId,
          'month': month,
          'page': page.toString(),
          'size': size.toString(),
        },
      ),
      logDebug: 'getNotifications',
    );
  }
}
