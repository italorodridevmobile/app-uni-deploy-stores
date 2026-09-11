import 'dart:convert';

class VaccineModel {
  final int? periodicity; // dias
  final DateTime dtApplication;
  final int? dose;
  final String name;
  final String? identificaton;

  VaccineModel({
    required this.periodicity,
    required this.dtApplication,
    required this.dose,
    required this.name,
    required this.identificaton,
  });

  DateTime? getNextDoseDate() {
    if (periodicity == null) return null;

    return dtApplication.add(Duration(days: periodicity!));
  }

  String getStatusNextDose() {
    final currentDate = DateTime.now();
    final nextDate = getNextDoseDate();

    if (nextDate == null) {
      return 'SAUDE_OCUPACIONAL';
    }

    if (currentDate.isAfter(nextDate)) {
      return 'EM_DIA';
    }

    return 'TOMAR';
  }

  VaccineModel copyWith({
    int? periodicity,
    DateTime? dtApplication,
    int? dose,
    String? name,
    String? identificaton,
  }) {
    return VaccineModel(
      periodicity: periodicity ?? this.periodicity,
      dtApplication: dtApplication ?? this.dtApplication,
      dose: dose ?? this.dose,
      name: name ?? this.name,
      identificaton: identificaton ?? this.identificaton,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'periodicity': periodicity,
      'dtApplication': dtApplication.toIso8601String(),
      'dose': dose,
      'name': name,
      'identificaton': identificaton,
    };
  }

  factory VaccineModel.fromMap(Map<String, dynamic> map) {
    return VaccineModel(
      periodicity: map['periodicity'] as int?,
      dtApplication: DateTime.parse(map['dtApplication']),
      dose: map['dose'] as int?,
      name: map['name'],
      identificaton: map['identificaton'],
    );
  }

  String toJson() => json.encode(toMap());

  factory VaccineModel.fromJson(String source) =>
      VaccineModel.fromMap(json.decode(source));
}
