class UserModel {
  final String id;
  final String name;
  final String email;
  final String subscriptionTier; // "free" | "pro" | "agency"
  final int successfulExchanges;
  final int reputationScore;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.subscriptionTier,
    required this.successfulExchanges,
    required this.reputationScore,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      subscriptionTier: json['subscriptionTier'] ?? 'free',
      successfulExchanges: json['successfulExchanges'] ?? 0,
      reputationScore: json['reputationScore'] ?? 90,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'subscriptionTier': subscriptionTier,
      'successfulExchanges': successfulExchanges,
      'reputationScore': reputationScore,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? subscriptionTier,
    int? successfulExchanges,
    int? reputationScore,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      successfulExchanges: successfulExchanges ?? this.successfulExchanges,
      reputationScore: reputationScore ?? this.reputationScore,
    );
  }
}
