class MonthlyChallengeModel {
  final int? id;
  final List<MonthlyChallengeUserModel>? collaborators;
  final String? status;
  final String? title;
  final String? type;
  final String? objective;
  final String? rules;
  final String? dateInit;
  final String? dateFinal;
  final String? photo;
  final int? points;
  final int? month;
  final String? managerName;
  final String? managerId;

  const MonthlyChallengeModel({
    this.id,
    this.collaborators,
    this.status,
    this.title,
    this.type,
    this.objective,
    this.rules,
    this.dateInit,
    this.dateFinal,
    this.photo,
    this.points,
    this.month,
    this.managerName,
    this.managerId,
  });

  factory MonthlyChallengeModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return MonthlyChallengeModel(
      id: json['id'] ?? 0,

      collaborators: (json['collaborators'] as List?)
              ?.map(
                (e) => MonthlyChallengeUserModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          [],

      title: json['title']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      objective: json['objective']?.toString() ?? '',
      rules: json['rules']?.toString() ?? '',
      dateInit: json['dateInit']?.toString() ?? '',
      dateFinal: json['dateFinal']?.toString() ?? '',
      photo: json['photo']?.toString() ?? '',

      points: json['points'] is int
          ? json['points']
          : int.tryParse(json['points'].toString()) ?? 0,

      month: json['month'] is int
          ? json['month']
          : int.tryParse(json['month'].toString()) ?? 0,

      managerId: json['managerId']?.toString() ?? '',
      managerName: json['managerName']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,

      'collaborators': collaborators
              ?.map((e) => e.toJson())
              .toList() ??
          [],

      'title': title,
      'type': type,
      'status': status,
      'objective': objective,
      'rules': rules,
      'dateInit': dateInit,
      'dateFinal': dateFinal,
      'photo': photo,
      'points': points,
      'month': month,
      'managerName': managerName,
      'managerId': managerId,
    };
  }

  MonthlyChallengeModel copyWith({
    int? id,
    List<MonthlyChallengeUserModel>? collaborators,
    String? status,
    String? title,
    String? type,
    String? objective,
    String? rules,
    String? dateInit,
    String? dateFinal,
    String? photo,
    int? points,
    int? month,
    String? managerName,
    String? managerId,
  }) {
    return MonthlyChallengeModel(
      id: id ?? this.id,
      collaborators: collaborators ?? this.collaborators,
      status: status ?? this.status,
      title: title ?? this.title,
      type: type ?? this.type,
      objective: objective ?? this.objective,
      rules: rules ?? this.rules,
      dateInit: dateInit ?? this.dateInit,
      dateFinal: dateFinal ?? this.dateFinal,
      photo: photo ?? this.photo,
      points: points ?? this.points,
      month: month ?? this.month,
      managerName: managerName ?? this.managerName,
      managerId: managerId ?? this.managerId,
    );
  }
}

class MonthlyChallengeUserModel {
  final String userId;
  final String userName;

  const MonthlyChallengeUserModel({
    required this.userId,
    required this.userName,
  });

  factory MonthlyChallengeUserModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return MonthlyChallengeUserModel(
      userId: json['userId']?.toString() ?? '',
      userName: json['userName']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
    };
  }

  MonthlyChallengeUserModel copyWith({
    String? userId,
    String? userName,
  }) {
    return MonthlyChallengeUserModel(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
    );
  }

  @override
  String toString() {
    return 'MonthlyChallengeUserModel(userId: $userId, userName: $userName)';
  }
}