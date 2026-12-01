/// Colega numa lista (busca, seguidores, seguindo) — GET /colleagues.
class ColleagueSummaryModel {
  ColleagueSummaryModel({
    required this.userId,
    required this.name,
    this.sector,
    this.position,
    this.photo,
    this.following = false,
    this.me = false,
  });

  final String userId;
  final String name;
  final String? sector;
  final String? position;

  /// Miniatura em base64 (null quando não há foto).
  final String? photo;

  /// Se o colaborador logado segue este colega. Mutável para o toggle otimista.
  bool following;

  /// Se é o próprio colaborador logado (não mostra botão de seguir).
  final bool me;

  factory ColleagueSummaryModel.fromJson(Map<String, dynamic> json) {
    return ColleagueSummaryModel(
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      sector: json['sector'],
      position: json['position'],
      photo: json['photo'],
      following: json['following'] ?? false,
      me: json['me'] ?? false,
    );
  }
}

/// Card de ranking do perfil.
class ColleagueRankingModel {
  const ColleagueRankingModel({
    required this.position,
    required this.balance,
    this.level,
    this.nextLevel,
    this.nextLevelPoints,
    this.pointsToNextLevel = 0,
  });

  final int position;
  final int balance;

  /// OURO / PRATA / BRONZE, ou null se ainda não atingiu nenhum.
  final String? level;
  final String? nextLevel;
  final int? nextLevelPoints;
  final int pointsToNextLevel;

  factory ColleagueRankingModel.fromJson(Map<String, dynamic> json) {
    return ColleagueRankingModel(
      position: _toInt(json['position']),
      balance: _toInt(json['balance']),
      level: json['level'],
      nextLevel: json['nextLevel'],
      nextLevelPoints: json['nextLevelPoints'] == null ? null : _toInt(json['nextLevelPoints']),
      pointsToNextLevel: _toInt(json['pointsToNextLevel']),
    );
  }
}

/// Perfil público de um colega — GET /colleagues/{userId} e /colleagues/me.
class ColleagueProfileModel {
  ColleagueProfileModel({
    required this.userId,
    required this.name,
    this.sector,
    this.position,
    this.bio,
    this.followersCount = 0,
    this.followingCount = 0,
    this.following = false,
    this.me = false,
    required this.ranking,
  });

  final String userId;
  final String name;
  final String? sector;
  final String? position;
  String? bio;
  int followersCount;
  final int followingCount;
  bool following;
  final bool me;
  final ColleagueRankingModel ranking;

  factory ColleagueProfileModel.fromJson(Map<String, dynamic> json) {
    return ColleagueProfileModel(
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      sector: json['sector'],
      position: json['position'],
      bio: json['bio'],
      followersCount: _toInt(json['followersCount']),
      followingCount: _toInt(json['followingCount']),
      following: json['following'] ?? false,
      me: json['me'] ?? false,
      ranking: ColleagueRankingModel.fromJson(
        Map<String, dynamic>.from(json['ranking'] ?? const {}),
      ),
    );
  }
}

/// Resposta de POST/DELETE /colleagues/{userId}/follow.
class FollowResultModel {
  const FollowResultModel({
    required this.userId,
    required this.following,
    required this.followersCount,
  });

  final String userId;
  final bool following;
  final int followersCount;

  factory FollowResultModel.fromJson(Map<String, dynamic> json) {
    return FollowResultModel(
      userId: json['userId'] ?? '',
      following: json['following'] ?? false,
      followersCount: _toInt(json['followersCount']),
    );
  }
}

int _toInt(dynamic value) => value is num ? value.toInt() : 0;
