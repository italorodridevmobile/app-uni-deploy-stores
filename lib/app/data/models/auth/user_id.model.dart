import 'dart:convert';

class UserIdModel {
  final String userId;

  UserIdModel({required this.userId});

  UserIdModel copyWith({String? userId}) {
    return UserIdModel(userId: userId ?? this.userId);
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'userId': userId};
  }

  factory UserIdModel.fromMap(Map<String, dynamic> map) {
    return UserIdModel(userId: map['userId'] as String);
  }

  String toJson() => json.encode(toMap());

  factory UserIdModel.fromJson(String source) =>
      UserIdModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'UserIdModel(userId: $userId)';

  @override
  bool operator ==(covariant UserIdModel other) {
    if (identical(this, other)) return true;

    return other.userId == userId;
  }

  @override
  int get hashCode => userId.hashCode;
}
