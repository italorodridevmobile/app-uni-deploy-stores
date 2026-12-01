import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

/// Registra e-mail/SMS do usuário no OneSignal usando apenas o SDK.
///
/// Antes isto era feito via REST API com a chave de administração do app
/// embutida no binário — qualquer pessoa que extraísse o APK/IPA poderia
/// enviar notificações para toda a base. O SDK não precisa de chave: ele
/// associa as inscrições ao usuário identificado por `OneSignal.login`
/// (chamado em `ConfigService.initOneSignal`). A inscrição de push é criada
/// automaticamente pelo próprio SDK.
class OneSignalRepository {
  Future<void> subscribeUser({String? phoneNumber, String? email}) async {
    try {
      if (email != null && email.isNotEmpty) {
        await OneSignal.User.addEmail(email);
      }
      if (phoneNumber != null && phoneNumber.isNotEmpty) {
        await OneSignal.User.addSms(phoneNumber);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[OneSignal.subscribeUser] $e');
    }
  }
}
