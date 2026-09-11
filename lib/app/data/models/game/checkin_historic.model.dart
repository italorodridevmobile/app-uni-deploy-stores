import '../../../modules/game/historic/enums/status_emotion_checkin.enum.dart';

class CheckInHistoricModel {
  int? id;
  String? userId;
  String? dateTime;
  String? type;
  String? emotionalStatus;
  String? physicalStatus;
  bool? exists;

  CheckInHistoricModel({
    this.id,
    this.userId,
    this.type,
    this.dateTime,
    this.emotionalStatus,
    this.physicalStatus,
    this.exists,
  });

  CheckInHistoricModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    dateTime = json['dateTime'];
    type = json['type'];
    emotionalStatus =
        json['emotionalStatus'] ?? StatusEmotionCheckInEnum.naoMarcado;
    physicalStatus =
        json['physicalStatus'] ?? StatusEmotionCheckInEnum.naoMarcado;
    exists = json['exists'] ?? true;
  }

  factory CheckInHistoricModel.empty() {
    return CheckInHistoricModel(
      dateTime: "",
      emotionalStatus: StatusEmotionCheckInEnum.naoMarcado.label,
      physicalStatus: StatusEmotionCheckInEnum.naoMarcado.label,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataJson = {};
    dataJson["id"] = id;
    dataJson["userId"] = userId;
    dataJson["type"] = type ?? TypeMotionCheckInEnum.entrada;
    dataJson["emotionalStatus"] =
        emotionalStatus ?? StatusEmotionCheckInEnum.naoMarcado;
    dataJson["physicalStatus"] =
        physicalStatus ?? StatusEmotionCheckInEnum.naoMarcado;
    dataJson["exists"] = exists ?? true;
    return dataJson;
  }

  @override
  String toString() {
    return 'CheckinHistoricModel('
        'id: $id, '
        'userId: $userId, '
        'dateTime: $dateTime, '
        'type: $type, '
        'emotionalStatus: $emotionalStatus, '
        'physicalStatus: $physicalStatus'
        ')';
  }
}
