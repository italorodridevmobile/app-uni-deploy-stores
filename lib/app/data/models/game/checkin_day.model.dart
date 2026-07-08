class CheckInDayModel {
  int? id;
  String? userId;
  String? dateTime;
  String? type;
  String? emotionalStatus;
  String? physicalStatus;

  CheckInDayModel({
    this.id,
    this.userId,
    this.type,
    this.dateTime,
    this.emotionalStatus,
    this.physicalStatus,
  });

  CheckInDayModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    dateTime = json['dateTime'];
    type = json['type'];
    emotionalStatus = json['emotionalStatus'];
    physicalStatus = json['physicalStatus'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataJson = {};
    dataJson["userId"] = userId;
    dataJson['dateTime'] = dateTime;
    dataJson["type"] = type;
    dataJson["emotionalStatus"] = emotionalStatus;
    dataJson["physicalStatus"] = physicalStatus;
    return dataJson;
  }
}
