import 'dart:convert';


class ProtocolVersionModel {
  final int versionCode;
  final String versionName;
  final DateTime? deprecationDate;
  
  ProtocolVersionModel({
    required this.versionCode,
    required this.versionName,
    this.deprecationDate,
  });

  ProtocolVersionModel copyWith({
    int? versionCode,
    String? versionName,
    DateTime? deprecationDate,
  }) {
    return ProtocolVersionModel(
      versionCode: versionCode ?? this.versionCode,
      versionName: versionName ?? this.versionName,
      deprecationDate: deprecationDate ?? this.deprecationDate,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'versionCode': versionCode,
      'versionName': versionName,
      'deprecationDate': deprecationDate?.millisecondsSinceEpoch,
    };
  }

  factory ProtocolVersionModel.fromMap(Map<String, dynamic> map) {
    return ProtocolVersionModel(
      versionCode: map['versionCode'] as int,
      versionName: map['versionName'] as String,
      deprecationDate: map['deprecationDate'] != null ? DateTime.parse(map['deprecationDate']) : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory ProtocolVersionModel.fromJson(String source) => ProtocolVersionModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'ProtocolVersionModel(versionCode: $versionCode, versionName: $versionName, deprecationDate: $deprecationDate)';

  @override
  bool operator ==(covariant ProtocolVersionModel other) {
    if (identical(this, other)) return true;
  
    return 
      other.versionCode == versionCode &&
      other.versionName == versionName &&
      other.deprecationDate == deprecationDate;
  }

  @override
  int get hashCode => versionCode.hashCode ^ versionName.hashCode ^ deprecationDate.hashCode;
} 
