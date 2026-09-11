class AuthenticationResponseModel {
  final String token;
  final int expires;
  final DateTime dateExpires;

  /// Indica que o cooperado autenticou com senha temporária e precisa trocá-la
  /// antes de acessar o app. Só vem preenchido no login de cooperado
  /// (`POST /login/cooperado`, campo `must_change_password`). É transitório:
  /// não é persistido junto do token.
  final bool mustChangePassword;

  AuthenticationResponseModel({
    required this.token,
    required this.expires,
    required this.dateExpires,
    this.mustChangePassword = false,
  });

  factory AuthenticationResponseModel.fromMap(Map<String, dynamic> json) {
    return AuthenticationResponseModel(
      token: json['access_token'],
      expires: json['expires_in'],
      dateExpires: DateTime.parse(json['date_expires']),
      mustChangePassword: json['must_change_password'] ?? false,
    );
  }

  factory AuthenticationResponseModel.fromJson(Map<String, dynamic> json) {
    var actualDate = DateTime.now();
    var newDate = actualDate.add(Duration(seconds: json['expires_in']));

    return AuthenticationResponseModel(
      token: json['access_token'],
      expires: json['expires_in'],
      dateExpires: newDate,
      mustChangePassword: json['must_change_password'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'access_token': token,
      'expires_in': expires,
      'date_expires': dateExpires.toIso8601String(),
    };
  }
}
