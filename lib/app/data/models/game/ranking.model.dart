class PositionRankingSectorModel {
  const PositionRankingSectorModel({
    required this.position,
    required this.score,
    required this.name,
  });

  final int position;
  final int score;
  final String name;

  factory PositionRankingSectorModel.fromMap(Map<String, dynamic> map) {
    return PositionRankingSectorModel(
      position: map['position'],
      score: map['balance'],
      name: map['sector'],
    );
  }
}

class PositionRankingIndividualModel extends PositionRankingSectorModel {
  const PositionRankingIndividualModel({
    required super.position,
    required super.score,
    required super.name,
    required this.sector,
    required this.photo,
    this.userId,
  });

  final String sector;
  final String? photo;
  final String? userId;

  factory PositionRankingIndividualModel.fromMap(Map<String, dynamic> map) {
    String sector = map['sector'] ?? "Setor não encontrado";

    return PositionRankingIndividualModel(
      position: map['position'],
      score: map['balance'],
      name: map['name'],
      sector: sector,
      photo: map['photo'],
      userId: map['userId'],
    );
  }
}
