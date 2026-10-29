// Modelos das campanhas de doação de alimentos (`/food-donations`).
// Quantidades chegam como número (BigDecimal no backend) e são lidas como double.

double? _toDouble(dynamic value) => value is num ? value.toDouble() : null;

List<Map<String, dynamic>> _maps(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : [];

class CampaignProgressModel {
  int targetBaskets;
  int completeBasketsPossible;
  int basketsDistributed;
  double overallProgressPercent;

  CampaignProgressModel.fromJson(Map<String, dynamic> json)
    : targetBaskets = json['targetBaskets'] ?? 0,
      completeBasketsPossible = json['completeBasketsPossible'] ?? 0,
      basketsDistributed = json['basketsDistributed'] ?? 0,
      overallProgressPercent = _toDouble(json['overallProgressPercent']) ?? 0;
}

class FoodCampaignSummaryModel {
  int? id;
  String? name;
  String? description;
  String? startDate;
  String? endDate;
  bool openForDonations;
  CampaignProgressModel? progress;
  List<String> mostNeededItems;

  FoodCampaignSummaryModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      name = json['name'],
      description = json['description'],
      startDate = json['startDate'],
      endDate = json['endDate'],
      openForDonations = json['openForDonations'] == true,
      progress = json['progress'] is Map
          ? CampaignProgressModel.fromJson(
              Map<String, dynamic>.from(json['progress']),
            )
          : null,
      mostNeededItems = json['mostNeededItems'] is List
          ? List<String>.from(json['mostNeededItems'])
          : [];
}

class FoodRequirementModel {
  int? id;
  int? foodItemId;
  String? foodItemName;
  String? unitLabel;
  double requiredQuantity;
  double receivedQuantity;
  double remainingQuantity;
  double progressPercent;
  bool mandatory;
  bool stillNeeded;
  String? needStatus;
  String? notes;

  FoodRequirementModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      foodItemId = json['foodItemId'],
      foodItemName = json['foodItemName'],
      unitLabel = json['unitLabel'],
      requiredQuantity = _toDouble(json['requiredQuantity']) ?? 0,
      receivedQuantity = _toDouble(json['receivedQuantity']) ?? 0,
      remainingQuantity = _toDouble(json['remainingQuantity']) ?? 0,
      progressPercent = _toDouble(json['progressPercent']) ?? 0,
      mandatory = json['mandatory'] == true,
      stillNeeded = json['stillNeeded'] == true,
      needStatus = json['needStatus'],
      notes = json['notes'];
}

class FoodCampaignModel {
  int? id;
  String? name;
  String? description;
  String? startDate;
  String? endDate;
  bool openForDonations;
  int needBonusPercent;
  CampaignProgressModel? progress;
  List<FoodRequirementModel> requirements;

  FoodCampaignModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      name = json['name'],
      description = json['description'],
      startDate = json['startDate'],
      endDate = json['endDate'],
      openForDonations = json['openForDonations'] == true,
      needBonusPercent = json['needBonusPercent'] ?? 0,
      progress = json['progress'] is Map
          ? CampaignProgressModel.fromJson(
              Map<String, dynamic>.from(json['progress']),
            )
          : null,
      requirements = _maps(
        json['requirements'],
      ).map(FoodRequirementModel.fromJson).toList();
}

/// Produto (embalagem) aceito na campanha, ex.: "Arroz Tio João 5 kg".
class FoodVariantModel {
  int? id;
  int? foodItemId;
  String? foodItemName;
  String? name;
  String? brand;
  String? barcode;
  double? quantityPerPackage;
  String? itemUnitLabel;

  FoodVariantModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      foodItemId = json['foodItemId'],
      foodItemName = json['foodItemName'],
      name = json['name'],
      brand = json['brand'],
      barcode = json['barcode'],
      quantityPerPackage = _toDouble(json['quantityPerPackage']),
      itemUnitLabel = json['itemUnitLabel'];

  String get displayName =>
      [name, brand].where((e) => e != null && e.isNotEmpty).join(' - ');
}

class BarcodeLookupModel {
  FoodVariantModel? variant;
  bool partOfCampaign;
  String? needStatus;
  int? estimatedPointsPerPackage;

  BarcodeLookupModel.fromJson(Map<String, dynamic> json)
    : variant = json['variant'] is Map
          ? FoodVariantModel.fromJson(Map<String, dynamic>.from(json['variant']))
          : null,
      partOfCampaign = json['partOfCampaign'] == true,
      needStatus = json['needStatus'],
      estimatedPointsPerPackage = json['estimatedPointsPerPackage'];
}

class DonationItemModel {
  int? id;
  String? foodItemName;
  String? variantName;
  String? unitLabel;
  int declaredPackages;
  int? acceptedPackages;
  double? declaredQuantity;
  double? acceptedQuantity;
  String? status;
  String? rejectionReason;
  int pointsAwarded;

  DonationItemModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      foodItemName = json['foodItemName'],
      variantName = json['variantName'],
      unitLabel = json['unitLabel'],
      declaredPackages = json['declaredPackages'] ?? 0,
      acceptedPackages = json['acceptedPackages'],
      declaredQuantity = _toDouble(json['declaredQuantity']),
      acceptedQuantity = _toDouble(json['acceptedQuantity']),
      status = json['status'],
      rejectionReason = json['rejectionReason'],
      pointsAwarded = json['pointsAwarded'] ?? 0;
}

class DonationModel {
  int? id;
  int? campaignId;
  String? campaignName;
  String? status;
  String? notes;
  String? reviewNotes;
  String? rejectionReason;
  String? reversalReason;
  int pointsAwarded;
  int? estimatedPoints;
  String? createdAt;
  List<DonationItemModel> items;

  DonationModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      campaignId = json['campaignId'],
      campaignName = json['campaignName'],
      status = json['status'],
      notes = json['notes'],
      reviewNotes = json['reviewNotes'],
      rejectionReason = json['rejectionReason'],
      reversalReason = json['reversalReason'],
      pointsAwarded = json['pointsAwarded'] ?? 0,
      estimatedPoints = json['estimatedPoints'],
      createdAt = json['createdAt'],
      items = _maps(json['items']).map(DonationItemModel.fromJson).toList();

  bool get isPending => status == 'PENDING';
}

class DonationPointsSummaryModel {
  int currentBalance;
  int totalPointsEarned;
  int confirmedDonations;
  int pendingDonations;

  DonationPointsSummaryModel.fromJson(Map<String, dynamic> json)
    : currentBalance = json['currentBalance'] ?? 0,
      totalPointsEarned = (json['totalPointsEarned'] as num?)?.toInt() ?? 0,
      confirmedDonations = (json['confirmedDonations'] as num?)?.toInt() ?? 0,
      pendingDonations = (json['pendingDonations'] as num?)?.toInt() ?? 0;
}

/// Item no carrinho da doação, ainda não enviado.
class DonationCartItem {
  final FoodVariantModel variant;
  int packages;
  final int? estimatedPointsPerPackage;

  DonationCartItem({
    required this.variant,
    this.packages = 1,
    this.estimatedPointsPerPackage,
  });
}
