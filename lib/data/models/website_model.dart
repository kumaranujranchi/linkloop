class WebsiteModel {
  final String id;
  final String userId;
  final String url;
  final String niche;
  final int dr;
  final int da;
  final String traffic;
  final String language;
  final String country;
  final String verificationType; // "dns" | "meta" | "html"
  final String verificationToken;
  final bool isVerified;
  final int metricsUpdatedAt;
  final int lastCheckedAt;

  WebsiteModel({
    required this.id,
    required this.userId,
    required this.url,
    required this.niche,
    required this.dr,
    required this.da,
    required this.traffic,
    required this.language,
    required this.country,
    required this.verificationType,
    required this.verificationToken,
    required this.isVerified,
    required this.metricsUpdatedAt,
    required this.lastCheckedAt,
  });

  factory WebsiteModel.fromJson(Map<String, dynamic> json) {
    return WebsiteModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      url: json['url'] ?? '',
      niche: json['niche'] ?? 'Technology',
      dr: json['dr'] ?? 0,
      da: json['da'] ?? 0,
      traffic: json['traffic'] ?? '0',
      language: json['language'] ?? 'English',
      country: json['country'] ?? 'Global',
      verificationType: json['verificationType'] ?? 'dns',
      verificationToken: json['verificationToken'] ?? '',
      isVerified: json['isVerified'] ?? false,
      metricsUpdatedAt: json['metricsUpdatedAt'] ?? 0,
      lastCheckedAt: json['lastCheckedAt'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'url': url,
      'niche': niche,
      'dr': dr,
      'da': da,
      'traffic': traffic,
      'language': language,
      'country': country,
      'verificationType': verificationType,
      'verificationToken': verificationToken,
      'isVerified': isVerified,
      'metricsUpdatedAt': metricsUpdatedAt,
      'lastCheckedAt': lastCheckedAt,
    };
  }

  WebsiteModel copyWith({
    String? id,
    String? userId,
    String? url,
    String? niche,
    int? dr,
    int? da,
    String? traffic,
    String? language,
    String? country,
    String? verificationType,
    String? verificationToken,
    bool? isVerified,
    int? metricsUpdatedAt,
    int? lastCheckedAt,
  }) {
    return WebsiteModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      url: url ?? this.url,
      niche: niche ?? this.niche,
      dr: dr ?? this.dr,
      da: da ?? this.da,
      traffic: traffic ?? this.traffic,
      language: language ?? this.language,
      country: country ?? this.country,
      verificationType: verificationType ?? this.verificationType,
      verificationToken: verificationToken ?? this.verificationToken,
      isVerified: isVerified ?? this.isVerified,
      metricsUpdatedAt: metricsUpdatedAt ?? this.metricsUpdatedAt,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
    );
  }
}
