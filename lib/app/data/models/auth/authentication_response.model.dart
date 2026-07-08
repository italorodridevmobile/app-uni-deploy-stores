class AuthenticationResponseModel {
  final String token;
  final int expires;
  final DateTime dateExpires;

  AuthenticationResponseModel({
    required this.token,
    required this.expires,
    required this.dateExpires,
  });

  factory AuthenticationResponseModel.fromMap(Map<String, dynamic> json) {
    return AuthenticationResponseModel(
      token: json['access_token'],
      expires: json['expires_in'],
      dateExpires: DateTime.parse(json['date_expires']),
    );
  }

  factory AuthenticationResponseModel.fromJson(Map<String, dynamic> json) {
    var actualDate = DateTime.now();
    var newDate = actualDate.add(Duration(seconds: json['expires_in']));

    return AuthenticationResponseModel(
      token: json['access_token'],
      expires: json['expires_in'],
      dateExpires: newDate,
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
