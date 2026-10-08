/// Convite criado no backend (POST /share-app).
class ShareAppModel {
  String? referralCode;
  String? shareLink;
  String? inviteeName;
  String? sharedAt;

  ShareAppModel({
    this.referralCode,
    this.shareLink,
    this.inviteeName,
    this.sharedAt,
  });

  ShareAppModel.fromJson(Map<String, dynamic> json) {
    referralCode = json['referralCode'];
    shareLink = json['shareLink'];
    inviteeName = json['inviteeName'];
    sharedAt = json['sharedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['referralCode'] = referralCode;
    data['shareLink'] = shareLink;
    data['inviteeName'] = inviteeName;
    data['sharedAt'] = sharedAt;
    return data;
  }
}

/// Resultado da validacao do codigo (POST /share-app/validate).
class ValidateShareModel {
  String? sharerName;
  int? pointsCredited;
  String? validatedAt;

  ValidateShareModel({this.sharerName, this.pointsCredited, this.validatedAt});

  ValidateShareModel.fromJson(Map<String, dynamic> json) {
    sharerName = json['sharerName'];
    pointsCredited = json['pointsCredited'];
    validatedAt = json['validatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sharerName'] = sharerName;
    data['pointsCredited'] = pointsCredited;
    data['validatedAt'] = validatedAt;
    return data;
  }
}

/// Convite feito pelo usuario logado (GET /share-app/mine).
class MyShareModel {
  String? inviteeName;
  String? inviteeSector;
  String? referralCode;
  String? status;
  String? sharedAt;
  String? validatedAt;

  MyShareModel({
    this.inviteeName,
    this.inviteeSector,
    this.referralCode,
    this.status,
    this.sharedAt,
    this.validatedAt,
  });

  bool get validated => status == 'VALIDADO';

  MyShareModel.fromJson(Map<String, dynamic> json) {
    inviteeName = json['inviteeName'];
    inviteeSector = json['inviteeSector'];
    referralCode = json['referralCode'];
    status = json['status'];
    sharedAt = json['sharedAt'];
    validatedAt = json['validatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['inviteeName'] = inviteeName;
    data['inviteeSector'] = inviteeSector;
    data['referralCode'] = referralCode;
    data['status'] = status;
    data['sharedAt'] = sharedAt;
    data['validatedAt'] = validatedAt;
    return data;
  }
}
