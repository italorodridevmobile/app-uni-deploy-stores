class CheckInMergedModel {
  DateTime date;
  String dateLabel;
  String dateKey;
  String checkInInit;
  String checkInFinal;
  String? emotionalStatusInit;
  String? emotionalStatusFinal;
  String? physicalStatusInit;
  String? physicalStatusFinal;
  bool? exists;
  bool? isSunday;

  CheckInMergedModel({
    required this.date,
    required this.dateLabel,
    required this.dateKey,
    required this.checkInInit,
    required this.checkInFinal,
    this.emotionalStatusInit,
    this.emotionalStatusFinal,
    this.physicalStatusInit,
    this.physicalStatusFinal,
    this.exists,
    this.isSunday,
  });
}
