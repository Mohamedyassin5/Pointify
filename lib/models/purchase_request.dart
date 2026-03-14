class PurchaseRequest {
  int userId;
  int cadeauId;
  
  PurchaseRequest({
    required this.userId,
    required this.cadeauId,
  });
  
  // Convert PurchaseRequest instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'UserId': userId,
      'CadeauId': cadeauId,
    };
  }
  
  // Create PurchaseRequest instance from JSON
  factory PurchaseRequest.fromJson(Map<String, dynamic> json) {
    return PurchaseRequest(
      userId: (json['UserId'] ?? json['userId']) as int,
      cadeauId: (json['CadeauId'] ?? json['cadeauId']) as int,
    );
  }
}