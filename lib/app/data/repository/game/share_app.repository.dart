import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../provider/api.provider.dart';

/// Compartilhamento do app com codigo de indicacao (backend: /share-app).
/// O usuario e sempre resolvido pelo token no backend, entao nao vai no body.
class ShareAppRepository {
  final ApiProvider api = ApiProvider();

  /// Convida o colega da [matriculate]. Sem retry: um reenvio apos timeout
  /// cairia em 409 "colaborador ja convidado" mesmo com o convite criado.
  Future<Response> postShareApp({required String matriculate}) async {
    return await api.sendPost(
      router: '/share-app',
      body: {"matriculate": matriculate},
    );
  }

  /// Valida o codigo recebido; quem compartilhou ganha os pontos. Sem retry
  /// pelo mesmo motivo: o reenvio responderia "codigo ja utilizado".
  Future<Response> postValidateShare({required String referralCode}) async {
    return await api.sendPost(
      router: '/share-app/validate',
      body: {"referralCode": referralCode},
    );
  }

  /// Convites feitos pelo usuario logado.
  Future<Response> getMyShares() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/share-app/mine'),
      logDebug: 'getMyShares',
    );
  }
}
