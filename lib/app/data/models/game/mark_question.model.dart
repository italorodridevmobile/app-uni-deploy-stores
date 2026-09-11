import 'dart:convert';

import '../auth/user_id.model.dart';

class MarkQuestionModel extends UserIdModel {
  int optionId;

  MarkQuestionModel({required super.userId, required this.optionId});

  MarkQuestionModel copyWith({String? userId, int? optionId}) {
    return MarkQuestionModel(
      userId: userId ?? this.userId,
      optionId: optionId ?? this.optionId,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'userId': userId, 'optionId': optionId};
  }

  factory MarkQuestionModel.fromMap(Map<String, dynamic> map) {
    return MarkQuestionModel(
      userId: map['userId'] as String,
      optionId: map['optionId'] as int,
    );
  }

  @override
  String toJson() => json.encode(toMap());

  factory MarkQuestionModel.fromJson(String source) =>
      MarkQuestionModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'MarkQuestionModel(optionId: $optionId)';

  @override
  bool operator ==(covariant MarkQuestionModel other) {
    if (identical(this, other)) return true;

    return other.optionId == optionId;
  }

  @override
  int get hashCode => optionId.hashCode;
}
