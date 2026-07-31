import '../../../modules/collaborator/jobportal/enums/feedback_reason.enum.dart';

class ApplicationFeedbackModel {
  FeedbackReasonEnum motivo;
  String? mensagemAdicional;

  ApplicationFeedbackModel({required this.motivo, this.mensagemAdicional});

  ApplicationFeedbackModel.fromJson(Map<String, dynamic> json)
    : motivo = FeedbackReasonEnum.fromKey(json['motivo']),
      mensagemAdicional = json['mensagemAdicional'];

  Map<String, dynamic> toJson() {
    return {'motivo': motivo.key, 'mensagemAdicional': mensagemAdicional};
  }
}
