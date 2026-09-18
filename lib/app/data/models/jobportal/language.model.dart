import '../../../modules/collaborator/jobportal/enums/language_level.enum.dart';

class LanguageModel {
  String id;
  String idioma;
  LanguageLevelEnum nivel;

  LanguageModel({
    required this.id,
    required this.idioma,
    this.nivel = LanguageLevelEnum.basico,
  });

  /// Mapeia `CareerLanguageResponse` do backend `career`.
  LanguageModel.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      idioma = json['language'] ?? '',
      nivel = LanguageLevelEnum.fromKey(json['level'] ?? '');

  Map<String, dynamic> toJson() {
    return {'language': idioma, 'level': nivel.key};
  }
}
