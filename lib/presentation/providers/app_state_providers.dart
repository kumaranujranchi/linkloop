import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../../data/models/website_model.dart';
import '../../data/models/exchange_model.dart';
import '../../data/models/message_model.dart';
import '../../data/sources/mock_database.dart';
import '../../data/sources/convex_api_client.dart';

// 1. Backend settings providers
final backendModeProvider = StateProvider<bool>((ref) => true); // true = Mock mode (default), false = Live Convex

final convexUrlProvider = StateProvider<String>((ref) => 'https://marvelous-dachshund-803.convex.site'); // Default active deployment url

final convexClientProvider = Provider<ConvexApiClient>((ref) {
  final url = ref.watch(convexUrlProvider);
  return ConvexApiClient(baseUrl: url);
});

// 2. Authentication Provider
class AuthNotifier extends StateNotifier<UserModel?> {
  final Ref ref;
  AuthNotifier(this.ref) : super(null) {
    // Auto-login default user on startup
    state = MockDatabase().currentUser;
  }

  Future<bool> signIn(String email, String password) async {
    final useMock = ref.read(backendModeProvider);
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 600));
      final db = MockDatabase();
      final matched = db.users.firstWhere(
        (u) => u.email == email,
        orElse: () => UserModel(id: '', name: '', email: '', subscriptionTier: 'free', successfulExchanges: 0, reputationScore: 0),
      );
      if (matched.id.isNotEmpty) {
        state = matched;
        return true;
      }
      // If user doesn't exist, register them
      final newUser = UserModel(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        name: email.split('@').first,
        email: email,
        subscriptionTier: 'free',
        successfulExchanges: 0,
        reputationScore: 90,
      );
      db.users.add(newUser);
      state = newUser;
      return true;
    } else {
      // Live Convex Authentication (via HTTP Actions)
      try {
        final client = ref.read(convexClientProvider);
        UserModel? user = await client.getUser(email);
        if (user == null) {
          // Register
          user = await client.createUser(email.split('@').first, email, 'free');
        }
        state = user;
        return true;
      } catch (e) {
        return false;
      }
    }
  }

  void signOut() {
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, UserModel?>((ref) => AuthNotifier(ref));

// 3. User's own websites list provider
class MyWebsitesNotifier extends StateNotifier<List<WebsiteModel>> {
  final Ref ref;
  MyWebsitesNotifier(this.ref) : super([]) {
    loadWebsites();
  }

  Future<void> loadWebsites() async {
    final useMock = ref.read(backendModeProvider);
    final user = ref.read(authProvider);
    if (user == null) return;

    if (useMock) {
      final db = MockDatabase();
      state = db.websites.where((w) => w.userId == user.id).toList();
    } else {
      try {
        final client = ref.read(convexClientProvider);
        final sites = await client.listUserWebsites(user.id);
        state = sites;
      } catch (_) {}
    }
  }

  Future<bool> addWebsite(String url, String niche, String language, String country, String verificationType) async {
    final useMock = ref.read(backendModeProvider);
    final user = ref.read(authProvider);
    if (user == null) return false;

    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 500));
      final db = MockDatabase();
      final newSite = WebsiteModel(
        id: 'site_${DateTime.now().millisecondsSinceEpoch}',
        userId: user.id,
        url: url,
        niche: niche,
        dr: 42,
        da: 38,
        traffic: '15k',
        language: language,
        country: country,
        verificationType: verificationType,
        verificationToken: 'linkloop-site-verification=${MathRandomString(12)}',
        isVerified: false,
        metricsUpdatedAt: DateTime.now().millisecondsSinceEpoch,
        lastCheckedAt: DateTime.now().millisecondsSinceEpoch,
      );
      db.websites.add(newSite);
      state = [...state, newSite];
      return true;
    } else {
      try {
        final client = ref.read(convexClientProvider);
        await client.addWebsite(user.id, url, niche, language, country, verificationType);
        await loadWebsites();
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  Future<bool> verifyOwnership(String siteId) async {
    final useMock = ref.read(backendModeProvider);
    if (useMock) {
      await Future.delayed(const Duration(seconds: 1));
      final db = MockDatabase();
      final index = db.websites.indexWhere((w) => w.id == siteId);
      if (index != -1) {
        db.websites[index] = db.websites[index].copyWith(
          isVerified: true,
          lastCheckedAt: DateTime.now().millisecondsSinceEpoch,
        );
        state = state.map((w) => w.id == siteId ? db.websites[index] : w).toList();
        return true;
      }
      return false;
    } else {
      try {
        final client = ref.read(convexClientProvider);
        final success = await client.verifyWebsite(siteId);
        if (success) {
          await loadWebsites();
        }
        return success;
      } catch (_) {
        return false;
      }
    }
  }
}

final myWebsitesProvider = StateNotifierProvider<MyWebsitesNotifier, List<WebsiteModel>>((ref) => MyWebsitesNotifier(ref));

// 4. Discovery Marketplace Provider
class MarketplaceNotifier extends StateNotifier<List<WebsiteModel>> {
  final Ref ref;
  MarketplaceNotifier(this.ref) : super([]) {
    loadMarketplace();
  }

  Future<void> loadMarketplace({String? niche, int? minDr, String? language}) async {
    final useMock = ref.read(backendModeProvider);
    if (useMock) {
      final db = MockDatabase();
      var results = db.websites.where((w) => w.isVerified && w.userId != db.currentUser.id).toList();

      if (niche != null && niche != 'All') {
        results = results.where((w) => w.niche.toLowerCase() == niche.toLowerCase()).toList();
      }
      if (minDr != null) {
        results = results.where((w) => w.dr >= minDr).toList();
      }
      if (language != null && language != 'All') {
        results = results.where((w) => w.language.toLowerCase().contains(language.toLowerCase())).toList();
      }
      state = results;
    } else {
      try {
        final client = ref.read(convexClientProvider);
        final sites = await client.listMarketplace(niche: niche, minDr: minDr, language: language);
        state = sites;
      } catch (_) {}
    }
  }
}

final marketplaceProvider = StateNotifierProvider<MarketplaceNotifier, List<WebsiteModel>>((ref) => MarketplaceNotifier(ref));

// 5. Exchange Requests Provider
class ExchangeRequestsNotifier extends StateNotifier<List<ExchangeModel>> {
  final Ref ref;
  ExchangeRequestsNotifier(this.ref) : super([]) {
    loadExchanges();
  }

  Future<void> loadExchanges() async {
    final useMock = ref.read(backendModeProvider);
    final user = ref.read(authProvider);
    if (user == null) return;

    if (useMock) {
      final db = MockDatabase();
      // Populate exchange details manually
      final myRequests = db.exchangeRequests.where((req) {
        final senderSite = db.websites.firstWhere((w) => w.id == req.senderSiteId, orElse: () => WebsiteModel(id: '', userId: '', url: '', niche: '', dr: 0, da: 0, traffic: '', language: '', country: '', verificationType: '', verificationToken: '', isVerified: false, metricsUpdatedAt: 0, lastCheckedAt: 0));
        final receiverSite = db.websites.firstWhere((w) => w.id == req.receiverSiteId, orElse: () => WebsiteModel(id: '', userId: '', url: '', niche: '', dr: 0, da: 0, traffic: '', language: '', country: '', verificationType: '', verificationToken: '', isVerified: false, metricsUpdatedAt: 0, lastCheckedAt: 0));
        return senderSite.userId == user.id || receiverSite.userId == user.id;
      }).map((req) {
        final senderSite = db.websites.firstWhere((w) => w.id == req.senderSiteId);
        final receiverSite = db.websites.firstWhere((w) => w.id == req.receiverSiteId);
        return req.copyWith(senderSite: senderSite, receiverSite: receiverSite);
      }).toList();
      state = myRequests;
    } else {
      try {
        final client = ref.read(convexClientProvider);
        final list = await client.listUserExchanges(user.id);
        state = list;
      } catch (_) {}
    }
  }

  Future<String?> requestExchange(String senderSiteId, String receiverSiteId, String proposalText) async {
    final useMock = ref.read(backendModeProvider);
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 500));
      final db = MockDatabase();
      final newReqId = 'request_${DateTime.now().millisecondsSinceEpoch}';
      final newReq = ExchangeModel(
        id: newReqId,
        senderSiteId: senderSiteId,
        receiverSiteId: receiverSiteId,
        status: 'pending',
        proposalText: proposalText,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );
      db.exchangeRequests.add(newReq);
      
      // Auto populate first chat message
      db.messages.add(MessageModel(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        requestId: newReqId,
        senderId: 'sender',
        body: proposalText,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ));

      await loadExchanges();
      return newReqId;
    } else {
      try {
        final client = ref.read(convexClientProvider);
        final reqId = await client.createExchange(senderSiteId, receiverSiteId, proposalText);
        await loadExchanges();
        return reqId;
      } catch (_) {
        return null;
      }
    }
  }

  Future<void> updateStatus(String requestId, String status) async {
    final useMock = ref.read(backendModeProvider);
    if (useMock) {
      final db = MockDatabase();
      final index = db.exchangeRequests.indexWhere((req) => req.id == requestId);
      if (index != -1) {
        db.exchangeRequests[index] = db.exchangeRequests[index].copyWith(status: status);
        
        // If status verified, update reputation
        if (status == 'verified') {
          db.currentUser = db.currentUser.copyWith(
            successfulExchanges: db.currentUser.successfulExchanges + 1,
            reputationScore: MathMin(100, db.currentUser.reputationScore + 2),
          );
          ref.read(authProvider.notifier).state = db.currentUser;
        }

        await loadExchanges();
      }
    } else {
      try {
        final client = ref.read(convexClientProvider);
        await client.updateExchangeStatus(requestId, status);
        await loadExchanges();
      } catch (_) {}
    }
  }

  Future<bool> verifyLink(String requestId) async {
    final useMock = ref.read(backendModeProvider);
    if (useMock) {
      await Future.delayed(const Duration(seconds: 2));
      final db = MockDatabase();
      final index = db.exchangeRequests.indexWhere((req) => req.id == requestId);
      if (index != -1) {
        db.exchangeRequests[index] = db.exchangeRequests[index].copyWith(status: 'verified');
        
        // Update reputation
        db.currentUser = db.currentUser.copyWith(
          successfulExchanges: db.currentUser.successfulExchanges + 1,
          reputationScore: MathMin(100, db.currentUser.reputationScore + 2),
        );
        ref.read(authProvider.notifier).state = db.currentUser;
        await loadExchanges();
        return true;
      }
      return false;
    } else {
      try {
        final client = ref.read(convexClientProvider);
        final success = await client.verifyLink(requestId);
        if (success) {
          await loadExchanges();
        }
        return success;
      } catch (_) {
        return false;
      }
    }
  }
}

final exchangeRequestsProvider = StateNotifierProvider<ExchangeRequestsNotifier, List<ExchangeModel>>((ref) => ExchangeRequestsNotifier(ref));

// 6. Chat Messages Provider family
class ChatMessagesNotifier extends StateNotifier<List<MessageModel>> {
  final Ref ref;
  final String requestId;
  Timer? _pollingTimer;

  ChatMessagesNotifier(this.ref, this.requestId) : super([]) {
    loadMessages();
    
    // In Convex Live Mode, we long-poll messages every 4 seconds to simulate real-time updates
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!ref.read(backendModeProvider)) {
        loadMessages();
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> loadMessages() async {
    final useMock = ref.read(backendModeProvider);
    if (useMock) {
      final db = MockDatabase();
      state = db.messages.where((m) => m.requestId == requestId).toList();
    } else {
      try {
        final client = ref.read(convexClientProvider);
        final msgs = await client.listMessages(requestId);
        state = msgs;
      } catch (_) {}
    }
  }

  Future<void> sendMessage(String body, {LinkPreviewModel? linkPreview}) async {
    final useMock = ref.read(backendModeProvider);
    if (useMock) {
      final db = MockDatabase();
      final newMsg = MessageModel(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        requestId: requestId,
        senderId: 'sender',
        body: body,
        linkPreview: linkPreview,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
      db.messages.add(newMsg);
      state = [...state, newMsg];

      // Interactive Wow factor: Generate auto mock Sarah replies in default chat
      if (requestId == 'request_john_sarah' && linkPreview == null) {
        Timer(const Duration(seconds: 2), () {
          final replyMsg = MessageModel(
            id: 'msg_${DateTime.now().millisecondsSinceEpoch + 1}',
            requestId: requestId,
            senderId: 'receiver', // Sarah
            body: _getRandomSarahReply(body),
            timestamp: DateTime.now().millisecondsSinceEpoch,
          );
          db.messages.add(replyMsg);
          state = [...state, replyMsg];
        });
      }
    } else {
      try {
        final client = ref.read(convexClientProvider);
        await client.sendMessage(requestId, 'sender', body, linkPreview: linkPreview);
        await loadMessages();
      } catch (_) {}
    }
  }

  String _getRandomSarahReply(String userMsg) {
    userMsg = userMsg.toLowerCase();
    if (userMsg.contains('verified') || userMsg.contains('health') || userMsg.contains('check')) {
      return "I ran the backlink check! It shows up on the server as 'verified'. Your successful exchange count should have increased! 👍";
    }
    if (userMsg.contains('hello') || userMsg.contains('hi')) {
      return "Hello John! Did you review the TechStartup.io statistics I shared? I am looking to exchange with a high DR property.";
    }
    if (userMsg.contains('propose') || userMsg.contains('exchange') || userMsg.contains('deal')) {
      return "That sounds like a fair deal. I'll add your link to my resource page. Let's make sure it is a Dofollow link!";
    }
    return "Awesome! Let me review this detail. Once it's placed, I'll trigger the link validation in our chat menu.";
  }
}

final chatMessagesProvider = StateNotifierProvider.family<ChatMessagesNotifier, List<MessageModel>, String>((ref, requestId) => ChatMessagesNotifier(ref, requestId));

// Custom Helpers
String MathRandomString(int len) {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final r = DateTime.now().millisecondsSinceEpoch;
  return List.generate(len, (i) => chars[(r + i) % chars.length]).join();
}

int MathMin(int a, int b) => a < b ? a : b;
