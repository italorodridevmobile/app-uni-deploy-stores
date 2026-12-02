import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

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
