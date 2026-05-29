class LinkPreviewModel {
  final String domain;
  final String niche;
  final int dr;
  final String traffic;
  final bool isRelevance;

  LinkPreviewModel({
    required this.domain,
    required this.niche,
    required this.dr,
    required this.traffic,
    required this.isRelevance,
  });

  factory LinkPreviewModel.fromJson(Map<String, dynamic> json) {
    return LinkPreviewModel(
      domain: json['domain'] ?? '',
      niche: json['niche'] ?? '',
      dr: json['dr'] ?? 0,
      traffic: json['traffic'] ?? '0',
      isRelevance: json['isRelevance'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'domain': domain,
      'niche': niche,
      'dr': dr,
      'traffic': traffic,
      'isRelevance': isRelevance,
    };
  }
}

class MessageModel {
  final String id;
  final String requestId;
  final String senderId; // "sender" | "receiver"
  final String body;
  final int timestamp;
  final LinkPreviewModel? linkPreview;

  MessageModel({
    required this.id,
    required this.requestId,
    required this.senderId,
    required this.body,
    required this.timestamp,
    this.linkPreview,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'] ?? json['id'] ?? '',
      requestId: json['requestId'] ?? '',
      senderId: json['senderId'] ?? '',
      body: json['body'] ?? '',
      timestamp: json['timestamp'] ?? 0,
      linkPreview: json['linkPreview'] != null
          ? LinkPreviewModel.fromJson(Map<String, dynamic>.from(json['linkPreview']))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestId': requestId,
      'senderId': senderId,
      'body': body,
      'timestamp': timestamp,
      'linkPreview': linkPreview?.toJson(),
    };
  }
}
