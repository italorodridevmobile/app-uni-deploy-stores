import 'dart:convert';

class HistoricPurchaseModel {
  String title;
  String? icon;
  int unitPrice;
  int totalValue;
  int oldBalance;
  int newBalance;
  DateTime purchaseDate;

  HistoricPurchaseModel({
    required this.title,
    this.icon,
    required this.unitPrice,
    required this.totalValue,
    required this.oldBalance,
    required this.newBalance,
    required this.purchaseDate,
  });

  HistoricPurchaseModel copyWith({
    String? title,
    String? icon,
    int? unitPrice,
    int? totalValue,
    int? oldBalance,
    int? newBalance,
    DateTime? purchaseDate,
  }) {
    return HistoricPurchaseModel(
      title: title ?? this.title,
      icon: icon ?? this.icon,
      unitPrice: unitPrice ?? this.unitPrice,
      totalValue: totalValue ?? this.totalValue,
      oldBalance: oldBalance ?? this.oldBalance,
      newBalance: newBalance ?? this.newBalance,
      purchaseDate: purchaseDate ?? this.purchaseDate,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'icon': icon,
      'unitPrice': unitPrice,
      'totalValue': totalValue,
      'oldBalance': oldBalance,
      'newBalance': newBalance,
      'purchaseDate': purchaseDate.millisecondsSinceEpoch,
    };
  }

  factory HistoricPurchaseModel.fromMap(Map<String, dynamic> map) {
    return HistoricPurchaseModel(
      title: map['title'] as String,
      icon: map['icon'] != null ? map['icon'] as String : null,
      unitPrice: map['unitPrice'] as int,
      totalValue: map['totalValue'] as int,
      oldBalance: map['oldBalance'] as int,
      newBalance: map['newBalance'] as int,
      purchaseDate: DateTime.parse(map['changeDate']),
    );
  }

  String toJson() => json.encode(toMap());

  factory HistoricPurchaseModel.fromJson(String source) =>
      HistoricPurchaseModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'HistoricBalanceModel(title: $title, icon: $icon, unitPrice: $unitPrice, totalValue: $totalValue, oldBalance: $oldBalance, newBalance: $newBalance, purchaseDate: $purchaseDate)';
  }

  @override
  bool operator ==(covariant HistoricPurchaseModel other) {
    if (identical(this, other)) return true;

    return other.title == title &&
        other.icon == icon &&
        other.unitPrice == unitPrice &&
        other.totalValue == totalValue &&
        other.oldBalance == oldBalance &&
        other.newBalance == newBalance &&
        other.purchaseDate == purchaseDate;
  }

  @override
  int get hashCode {
    return title.hashCode ^
        icon.hashCode ^
        unitPrice.hashCode ^
        totalValue.hashCode ^
        oldBalance.hashCode ^
        newBalance.hashCode ^
        purchaseDate.hashCode;
  }
}
