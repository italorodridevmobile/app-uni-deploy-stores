import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get_rx/get_rx.dart';

import '../collaborator/option.model.dart';

class QuestionModel {
  final int id;
  final String title;
  final String? description;
  final List<OptionModel> options;
  Rx<int?> selectedOptionId = Rx(null);

  QuestionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.options,
    required int? selectedOptionId,
  }) : selectedOptionId = selectedOptionId.obs;

  QuestionModel copyWith({
    int? id,
    String? title,
    String? description,
    List<OptionModel>? options,
    int? selectedOptionId,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      options: options ?? this.options,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId.value,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'options': options.map((x) => x.toMap()).toList(),
      'selectedOptionId': selectedOptionId.value,
    };
  }

  factory QuestionModel.fromMap(Map<String, dynamic> map) {
    return QuestionModel(
      id: map['id'],
      title: map['title'] as String,
      description: map['description'] as String?,
      options: List<OptionModel>.from(
        (map['options']).map<OptionModel>(
          (x) => OptionModel.fromMap(x as Map<String, dynamic>),
        ),
      ),
      selectedOptionId: map['selectedOptionId'],
    );
  }

  String toJson() => json.encode(toMap());

  factory QuestionModel.fromJson(String source) =>
      QuestionModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() =>
      'QuestionModel(title: $title, description: $description, options: $options, selectedOptionId: $selectedOptionId)';

  @override
  bool operator ==(covariant QuestionModel other) {
    if (identical(this, other)) return true;

    return other.title == title &&
        other.description == description &&
        other.selectedOptionId.value == selectedOptionId.value &&
        listEquals(other.options, options);
  }

  @override
  int get hashCode => title.hashCode ^ description.hashCode ^ options.hashCode;
}
