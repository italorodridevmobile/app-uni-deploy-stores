import 'internal_job.model.dart';

class RecommendedJobModel {
  InternalJobModel job;

  /// Percentual mockado de compatibilidade (0-100).
  /// Estrutura preparada para futuramente vir calculado pelo backend.
  int matchPercentage;
  String compatibilityReason;

  RecommendedJobModel({
    required this.job,
    this.matchPercentage = 0,
    this.compatibilityReason = '',
  });

  RecommendedJobModel.fromJson(Map<String, dynamic> json)
    : job = InternalJobModel.fromJson(json['job']),
      matchPercentage = json['matchPercentage'] ?? 0,
      compatibilityReason = json['compatibilityReason'] ?? '';

  Map<String, dynamic> toJson() {
    return {
      'job': job.toJson(),
      'matchPercentage': matchPercentage,
      'compatibilityReason': compatibilityReason,
    };
  }
}
