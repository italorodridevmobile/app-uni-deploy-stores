class HistoricPointsModel {
  String? id;
  int? amount;
  int? newbalance;
  int? oldbalance;
  String? reason;
  String? timestamp;
  String? userid;

  HistoricPointsModel({
    this.id,
    this.amount,
    this.newbalance,
    this.oldbalance,
    this.reason,
    this.timestamp,
    this.userid,
  });

  HistoricPointsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    amount = json['amount'];
    newbalance = json['newBalance'];
    oldbalance = json['oldBalance'];
    reason = json['reason'];
    timestamp = json['timestamp'];
    userid = json['userId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['amount'] = amount;
    data['newBalance'] = newbalance;
    data['oldBalance'] = oldbalance;
    data['reason'] = reason;
    data['timestamp'] = timestamp;
    data['userId'] = userid;
    return data;
  }
}
