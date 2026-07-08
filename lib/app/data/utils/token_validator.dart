import 'package:get/get.dart';

import '../../services/authentication.service.dart';

class InvalidTokenException implements Exception {
  String message;

  InvalidTokenException(this.message);
}

class TokenValidator {
  static Map<String, String> getHeaders({bool skipAuthorization = false}) {
    final AuthenticationService authenticationService =
        Get.find<AuthenticationService>();

    if (skipAuthorization) {
      return {'Content-Type': 'application/json', 'Accept': 'application/json'};
    } else {
      var tokenObject = authenticationService.tokenObject;

      if (tokenObject == null)
        throw InvalidTokenException("Not founded token!");

      if (!(tokenObject.dateExpires.isAfter(DateTime.now()))) {
        throw InvalidTokenException("Token is expired!");
      }

      return {
        'Authorization': 'Bearer ${authenticationService.tokenObject!.token}',
        'Content-Type': 'application/json',
        'Accept': '*/*',
      };
    }
  }
}
