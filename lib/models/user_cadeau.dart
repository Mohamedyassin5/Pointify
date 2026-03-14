class UserCadeau {
  int? id;
  int userId;
  int cadeauId;
  String cadeauTitle;
  String cadeauDescription;
  String? cadeauImageUrl;
  int pointsSpent;
  DateTime purchaseDate;

  UserCadeau({
    this.id,
    required this.userId,
    required this.cadeauId,
    required this.cadeauTitle,
    required this.cadeauDescription,
    this.cadeauImageUrl,
    required this.pointsSpent,
    required this.purchaseDate,
  });

  // Convert UserCadeau instance to JSON
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'UserId': userId,
      'CadeauId': cadeauId,
      'CadeauTitle': cadeauTitle,
      'CadeauDescription': cadeauDescription,
      'PointsSpent': pointsSpent,
      'PurchaseDate': purchaseDate.toIso8601String(),
    };
    
    // Only include Id if it's not null
    if (id != null) {
      json['Id'] = id;
    }
    
    // Only include CadeauImageUrl if it's not null
    if (cadeauImageUrl != null) {
      json['CadeauImageUrl'] = cadeauImageUrl;
    }
    
    return json;
  }

  // Create UserCadeau instance from JSON
  factory UserCadeau.fromJson(Map<String, dynamic> json) {
    return UserCadeau(
      id: (json['Id'] ?? json['id']) as int?,
      userId: (json['UserId'] ?? json['userId']) as int,
      cadeauId: (json['CadeauId'] ?? json['cadeauId']) as int,
      cadeauTitle: (json['CadeauTitle'] ?? json['cadeauTitle']) as String,
      cadeauDescription: (json['CadeauDescription'] ?? json['cadeauDescription']) as String,
      cadeauImageUrl: (json['CadeauImageUrl'] ?? json['cadeauImageUrl']) as String?,
      pointsSpent: (json['PointsSpent'] ?? json['pointsSpent']) as int,
      purchaseDate: DateTime.parse((json['PurchaseDate'] ?? json['purchaseDate']) as String),
    );
  }
}