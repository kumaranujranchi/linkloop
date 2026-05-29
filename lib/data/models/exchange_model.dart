import './website_model.dart';

class ExchangeModel {
  final String id;
  final String senderSiteId;
  final String receiverSiteId;
  final String status; // "pending" | "accepted" | "rejected" | "verified"
  final String proposalText;
  final int createdAt;
  final WebsiteModel? senderSite;
  final WebsiteModel? receiverSite;

  ExchangeModel({
    required this.id,
    required this.senderSiteId,
    required this.receiverSiteId,
    required this.status,
    required this.proposalText,
    required this.createdAt,
    this.senderSite,
    this.receiverSite,
  });

  factory ExchangeModel.fromJson(Map<String, dynamic> json) {
    return ExchangeModel(
      id: json['_id'] ?? json['id'] ?? '',
      senderSiteId: json['senderSiteId'] ?? '',
      receiverSiteId: json['receiverSiteId'] ?? '',
      status: json['status'] ?? 'pending',
      proposalText: json['proposalText'] ?? '',
      createdAt: json['createdAt'] ?? 0,
      senderSite: json['senderSite'] != null ? WebsiteModel.fromJson(json['senderSite']) : null,
      receiverSite: json['receiverSite'] != null ? WebsiteModel.fromJson(json['receiverSite']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderSiteId': senderSiteId,
      'receiverSiteId': receiverSiteId,
      'status': status,
      'proposalText': proposalText,
      'createdAt': createdAt,
      'senderSite': senderSite?.toJson(),
      'receiverSite': receiverSite?.toJson(),
    };
  }

  ExchangeModel copyWith({
    String? id,
    String? senderSiteId,
    String? receiverSiteId,
    String? status,
    String? proposalText,
    int? createdAt,
    WebsiteModel? senderSite,
    WebsiteModel? receiverSite,
  }) {
    return ExchangeModel(
      id: id ?? this.id,
      senderSiteId: senderSiteId ?? this.senderSiteId,
      receiverSiteId: receiverSiteId ?? this.receiverSiteId,
      status: status ?? this.status,
      proposalText: proposalText ?? this.proposalText,
      createdAt: createdAt ?? this.createdAt,
      senderSite: senderSite ?? this.senderSite,
      receiverSite: receiverSite ?? this.receiverSite,
    );
  }
}
