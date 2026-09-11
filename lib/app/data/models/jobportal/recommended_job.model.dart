import 'internal_job.model.dart';

class RecommendedJobModel {
  InternalJobModel job;

  /// Compatibilidade calculada pelo backend (0-100).
  int matchPercentage;
  String compatibilityReason;

  RecommendedJobModel({
    required this.job,
    this.matchPercentage = 0,
    this.compatibilityReason = '',
  });

  /// Mapeia `RecommendedJobResponse` do backend `career`.
  RecommendedJobModel.fromJson(Map<String, dynamic> json)
    : job = InternalJobModel.fromJson(json['job']),
      matchPercentage = json['compatibilityScore'] ?? 0,
      compatibilityReason =
          (json['matchingReasons'] as List?)?.join(' • ') ?? '';

  Map<String, dynamic> toJson() {
    return {
      'job': job.toJson(),
      'compatibilityScore': matchPercentage,
      'matchingReasons': compatibilityReason.isEmpty
          ? <String>[]
          : compatibilityReason.split(' • '),
    };
  }
}
