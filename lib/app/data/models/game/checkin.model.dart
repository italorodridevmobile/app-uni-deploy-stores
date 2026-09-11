import '../../../modules/game/historic/enums/status_emotion_checkin.enum.dart';

class CheckInModel {
  int? id;
  String? userId;
  String? dateTime;
  int? type;
  int? emotionalStatus;
  int? physicalStatus;
  String? typeStatus;

  CheckInModel({
    this.id,
    this.userId,
    this.type,
    this.dateTime,
    this.emotionalStatus,
    this.physicalStatus,
    this.typeStatus,
  });

  CheckInModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    dateTime = json['dateTime'];
    type = json['type'];
    emotionalStatus =
        json['emotionalStatus'] ?? StatusEmotionCheckInEnum.naoMarcado;
    physicalStatus =
        json['physicalStatus'] ?? StatusEmotionCheckInEnum.naoMarcado;
    typeStatus = json['typeStatus'];
  }

  factory CheckInModel.empty() {
    return CheckInModel(
      dateTime: "",
      emotionalStatus: StatusEmotionCheckInEnum.naoMarcado.code,
      physicalStatus: StatusEmotionCheckInEnum.naoMarcado.code,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataJson = {};
    dataJson["userId"] = userId;
    dataJson["type"] = type ?? TypeMotionCheckInEnum.entrada;
    dataJson["emotionalStatus"] =
        emotionalStatus ?? StatusEmotionCheckInEnum.naoMarcado;
    dataJson["physicalStatus"] =
        physicalStatus ?? StatusEmotionCheckInEnum.naoMarcado;
    dataJson["typeStatus"] = typeStatus ?? '';
    return dataJson;
  }
}
