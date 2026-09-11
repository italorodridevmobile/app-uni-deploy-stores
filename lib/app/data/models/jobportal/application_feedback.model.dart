import '../../../modules/collaborator/jobportal/enums/feedback_reason.enum.dart';

class ApplicationFeedbackModel {
  FeedbackReasonEnum motivo;
  String? mensagemAdicional;

  ApplicationFeedbackModel({required this.motivo, this.mensagemAdicional});

  /// Mapeia `JobApplicationFeedbackResponse` do backend `career`.
  ApplicationFeedbackModel.fromJson(Map<String, dynamic> json)
    : motivo = FeedbackReasonEnum.fromKey(json['reason'] ?? ''),
      mensagemAdicional = json['note'];

  Map<String, dynamic> toJson() {
    return {'reason': motivo.key, 'note': mensagemAdicional};
  }
}
