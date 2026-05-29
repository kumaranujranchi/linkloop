import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/website_model.dart';
import '../models/exchange_model.dart';
import '../models/message_model.dart';

class ConvexApiClient {
  final String baseUrl;

  ConvexApiClient({required this.baseUrl});

  // POST endpoint helper
  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Server Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      throw Exception("Request failed on $path: $e");
    }
  }

  // GET endpoint helper
  Future<dynamic> _get(String path, Map<String, String> queryParams) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);
    try {
      final response = await http.get(
        uri,
        headers: {"Content-Type": "application/json"},
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Server Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      throw Exception("Request failed on $path: $e");
    }
  }

  // Auth Operations
  Future<UserModel> createUser(String name, String email, String tier) async {
    final data = await _post('/api/users/create', {
      'name': name,
      'email': email,
      'subscriptionTier': tier,
    });
    return UserModel.fromJson(data);
  }

  Future<UserModel?> getUser(String email) async {
    try {
      final data = await _get('/api/users/get', {'email': email});
      if (data == null) return null;
      return UserModel.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  // Websites Operations
  Future<List<WebsiteModel>> listUserWebsites(String userId) async {
    final List<dynamic> data = await _get('/api/websites/list', {'userId': userId});
    return data.map((json) => WebsiteModel.fromJson(json)).toList();
  }

  Future<String> addWebsite(
    String userId,
    String url,
    String niche,
    String language,
    String country,
    String verificationType,
  ) async {
    final data = await _post('/api/websites/create', {
      'userId': userId,
      'url': url,
      'niche': niche,
      'language': language,
      'country': country,
      'verificationType': verificationType,
    });
    return data['id'];
  }

  Future<bool> verifyWebsite(String websiteId) async {
    final data = await _post('/api/websites/verify', {'id': websiteId});
    return data['success'] ?? false;
  }

  // Marketplace
  Future<List<WebsiteModel>> listMarketplace({
    String? niche,
    int? minDr,
    String? language,
  }) async {
    final params = <String, String>{};
    if (niche != null && niche != 'All') params['niche'] = niche;
    if (minDr != null) params['minDr'] = minDr.toString();
    if (language != null) params['language'] = language;

    final List<dynamic> data = await _get('/api/marketplace', params);
    return data.map((json) => WebsiteModel.fromJson(json)).toList();
  }

  // Exchanges
  Future<String> createExchange(
    String senderSiteId,
    String receiverSiteId,
    String proposalText,
  ) async {
    final data = await _post('/api/exchanges/create', {
      'senderSiteId': senderSiteId,
      'receiverSiteId': receiverSiteId,
      'proposalText': proposalText,
    });
    return data['id'];
  }

  Future<List<ExchangeModel>> listUserExchanges(String userId) async {
    final List<dynamic> data = await _get('/api/exchanges/list', {'userId': userId});
    return data.map((json) => ExchangeModel.fromJson(json)).toList();
  }

  Future<bool> updateExchangeStatus(String requestId, String status) async {
    final data = await _post('/api/exchanges/updateStatus', {
      'id': requestId,
      'status': status,
    });
    return data['success'] ?? false;
  }

  Future<bool> verifyLink(String requestId) async {
    final data = await _post('/api/exchanges/verifyLink', {
      'id': requestId,
    });
    return data['success'] ?? false;
  }

  // Messages
  Future<List<MessageModel>> listMessages(String requestId) async {
    final List<dynamic> data = await _get('/api/messages/list', {'requestId': requestId});
    return data.map((json) => MessageModel.fromJson(json)).toList();
  }

  Future<String> sendMessage(
    String requestId,
    String senderId,
    String body, {
    LinkPreviewModel? linkPreview,
  }) async {
    final payload = <String, dynamic>{
      'requestId': requestId,
      'senderId': senderId,
      'body': body,
    };
    if (linkPreview != null) {
      payload['linkPreview'] = linkPreview.toJson();
    }
    final data = await _post('/api/messages/send', payload);
    return data['id'];
  }
}
