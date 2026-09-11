class CoinsModel {
  String? userId;
  int? balance;

  CoinsModel({required this.userId, required this.balance});

  CoinsModel.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    balance = json['balance'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataJson = {};
    dataJson["userId"] = userId;
    dataJson["balance"] = balance;
    return dataJson;
  }
}
