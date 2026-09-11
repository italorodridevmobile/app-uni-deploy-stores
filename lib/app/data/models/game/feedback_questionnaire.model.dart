import 'dart:convert';
import '../../../modules/game/historic/enums/status_emotion_checkin.enum.dart';

class FeedbackQuestionnaireModel {
  final int id;
  final String indicative;
  final String title;
  final String description;
  final bool showWarning;
  final StatusEmotionCheckInEnum showIcon;
  final int initialScale;
  final int finalScale;

  FeedbackQuestionnaireModel({
    required this.id,
    required this.indicative,
    required this.title,
    required this.description,
    required this.showWarning,
    required this.showIcon,
    required this.initialScale,
    required this.finalScale,
  });

  FeedbackQuestionnaireModel copyWith({
    int? id,
    String? indicative,
    String? title,
    String? description,
    bool? showWarning,
    StatusEmotionCheckInEnum? showIcon,
    int? initialScale,
    int? finalScale,
  }) {
    return FeedbackQuestionnaireModel(
      id: id ?? this.id,
      indicative: indicative ?? this.indicative,
      title: title ?? this.title,
      description: description ?? this.description,
      showWarning: showWarning ?? this.showWarning,
      showIcon: showIcon ?? this.showIcon,
      initialScale: initialScale ?? this.initialScale,
      finalScale: finalScale ?? this.finalScale,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'indicative': indicative,
      'title': title,
      'description': description,
      'showWarning': showWarning,
      'showIcon': showIcon.code,
      'initialScale': initialScale,
      'finalScale': finalScale,
    };
  }

  factory FeedbackQuestionnaireModel.fromMap(Map<String, dynamic> map) {
    return FeedbackQuestionnaireModel(
      id: map['id'] as int,
      indicative: map['indicative'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      showWarning: map['showWarning'] as bool,
      showIcon: StatusEmotionCheckInEnum.fromKey(
        map['showIcon'] ?? StatusEmotionCheckInEnum.inexistente,
      ),
      initialScale: map['initialScale'] as int,
      finalScale: map['finalScale'] as int,
    );
  }

  String toJson() => json.encode(toMap());

  factory FeedbackQuestionnaireModel.fromJson(String source) =>
      FeedbackQuestionnaireModel.fromMap(
        json.decode(source) as Map<String, dynamic>,
      );

  @override
  String toString() {
    return 'FeedbackQuestionnaireModel(id: $id, indicative: $indicative, title: $title, description: $description, showWarning: $showWarning, showIcon: $showIcon, initialScale: $initialScale, finalScale: $finalScale)';
  }

  @override
  bool operator ==(covariant FeedbackQuestionnaireModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.indicative == indicative &&
        other.title == title &&
        other.description == description &&
        other.showWarning == showWarning &&
        other.showIcon == showIcon &&
        other.initialScale == initialScale &&
        other.finalScale == finalScale;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        indicative.hashCode ^
        title.hashCode ^
        description.hashCode ^
        showWarning.hashCode ^
        showIcon.hashCode ^
        initialScale.hashCode ^
        finalScale.hashCode;
  }
}
