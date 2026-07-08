import 'dart:convert';

import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/enums/questionnaire_images.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/enums/state_questionnaire.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/string_extensions.dart';
import 'package:flutter/widgets.dart';

class QuestionnaireHeaderModel {
  final int id;
  final String name;
  final QuestionnaireImagesEnum imageBackground;
  final String title;
  final String? preText;
  final Color colorBackground;
  final String description;
  final int? daysToUnblock;
  StateQuestionnaireEnum state;

  QuestionnaireHeaderModel({
    required this.id,
    required this.name,
    required this.imageBackground,
    required this.title,
    required this.preText,
    required this.colorBackground,
    required this.description,
    required this.state,
    required this.daysToUnblock
  });

  QuestionnaireHeaderModel copyWith({
    int? id,
    String? name,
    QuestionnaireImagesEnum? imageBackground,
    String? title,
    String? preText,
    Color? colorBackground,
    String? description,
    StateQuestionnaireEnum? state,
    int? daysToUnblock
  }) {
    return QuestionnaireHeaderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imageBackground: imageBackground ?? this.imageBackground,
      title: title ?? this.title,
      preText: this.preText,
      colorBackground: colorBackground ?? this.colorBackground,
      description: description ?? this.description,
      state: state ?? this.state,
      daysToUnblock: daysToUnblock ?? this.daysToUnblock
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'title': title,
      'preText': preText,
      'colorBackground': colorBackground.toString(),
      'description': description,
      'daysToUnblock': daysToUnblock
    };
  }

  factory QuestionnaireHeaderModel.fromMap(Map<String, dynamic> map) {
    return QuestionnaireHeaderModel(
      id: map['id'] as int,
      imageBackground: QuestionnaireImagesEnum.fromApi(map['imageBackground']),
      state: StateQuestionnaireEnum.fromApi(map['state']),
      name: map['name'] as String,
      title: map['title'] as String,
      preText: map['preText'] as String?,
      colorBackground: (map['colorBackground'] as String).toColor(),
      description: map['description'] as String,
      daysToUnblock: map['daysToUnblock'] as int?
    );
  }

  String toJson() => json.encode(toMap());

  factory QuestionnaireHeaderModel.fromJson(String source) =>
      QuestionnaireHeaderModel.fromMap(
        json.decode(source) as Map<String, dynamic>,
      );

  @override
  String toString() {
    return 'QuestionnaireHeaderModel(id: $id, name: $name, title: $title, preText: $preText, colorBackground: $colorBackground, description: $description, daysToUnblock: $daysToUnblock)';
  }

  @override
  bool operator ==(covariant QuestionnaireHeaderModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.title == title &&
        other.preText == preText &&
        other.colorBackground == colorBackground &&
        other.description == description &&
        other.daysToUnblock == daysToUnblock;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        title.hashCode ^
        colorBackground.hashCode ^
        description.hashCode ^
        daysToUnblock.hashCode;
  }
}
