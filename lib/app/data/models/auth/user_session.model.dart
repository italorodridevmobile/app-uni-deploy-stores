import 'dart:convert';
import '../../../modules/auth/login/enums/user_created_type.enum.dart';

class UserSession {
  final String userId;
  final String name;
  final int balance;
  final String? sector;
  final UserCreatedTypeEnum userType;

  UserSession({
    required this.userId,
    required this.name,
    required this.balance,
    required this.sector,
    required this.userType,
  });

  UserSession copyWith({
    String? userId,
    String? name,
    int? balance,
    String? sector,
    UserCreatedTypeEnum? userType,
  }) {
    return UserSession(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      sector: sector ?? this.sector,
      userType: userType ?? this.userType,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'name': name,
      'balance': balance,
      'sector': sector,
      'userType': userType.name,
    };
  }

  factory UserSession.fromMap(Map<String, dynamic> map) {
    return UserSession(
      userId: map['userId'] as String,
      name: map['name'] as String,
      balance: map['balance'] as int,
      sector: map['sector'] as String?,
      userType: UserCreatedTypeEnum.fromName(map['userType']),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserSession.fromJson(String source) => UserSession.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'UserSession(userId: $userId, name: $name, balance: $balance, sector: $sector, userType: $userType)';
  }

  @override
  bool operator ==(covariant UserSession other) {
    if (identical(this, other)) return true;
  
    return 
      other.userId == userId &&
      other.name == name &&
      other.balance == balance &&
      other.sector == sector &&
      other.userType == userType;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
      name.hashCode ^
      balance.hashCode ^
      sector.hashCode ^
      userType.hashCode;
  }
}
