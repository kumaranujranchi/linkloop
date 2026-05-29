import '../models/user_model.dart';
import '../models/website_model.dart';
import '../models/exchange_model.dart';
import '../models/message_model.dart';

class MockDatabase {
  // Currently signed-in user
  UserModel currentUser = UserModel(
    id: 'user_john',
    name: 'John Smith',
    email: 'john@linkloop.io',
    subscriptionTier: 'pro',
    successfulExchanges: 45,
    reputationScore: 98,
  );

  // User list
  final List<UserModel> users = [];

  // Websites list
  final List<WebsiteModel> websites = [];

  // Exchange requests list
  final List<ExchangeModel> exchangeRequests = [];

  // Messages list
  final List<MessageModel> messages = [];

  // Singleton instance
  static final MockDatabase _instance = MockDatabase._internal();
  factory MockDatabase() => _instance;

  MockDatabase._internal() {
    _seed();
  }

  void _seed() {
    users.addAll([
      currentUser,
      UserModel(
        id: 'user_sarah',
        name: 'Sarah',
        email: 'sarah@saasfounder.co',
        subscriptionTier: 'free',
        successfulExchanges: 12,
        reputationScore: 92,
      ),
      UserModel(
        id: 'user_techdaily',
        name: 'Alex',
        email: 'alex@techdaily.com',
        subscriptionTier: 'agency',
        successfulExchanges: 88,
        reputationScore: 99,
      ),
      UserModel(
        id: 'user_financeflow',
        name: 'Jane',
        email: 'jane@financeflow.io',
        subscriptionTier: 'free',
        successfulExchanges: 5,
        reputationScore: 88,
      ),
      UserModel(
        id: 'user_coderdaily',
        name: 'David',
        email: 'david@coderdaily.dev',
        subscriptionTier: 'pro',
        successfulExchanges: 54,
        reputationScore: 95,
      ),
    ]);

    websites.addAll([
      // Current user's site (John)
      WebsiteModel(
        id: 'site_john_linkloop',
        userId: 'user_john',
        url: 'linkloop.io',
        niche: 'B2B SaaS',
        dr: 56,
        da: 52,
        traffic: '40k',
        language: 'English (US)',
        country: 'United States',
        verificationType: 'dns',
        verificationToken: 'linkloop-site-verification=v8x9a2b4c6d8e0f2',
        isVerified: false,
        metricsUpdatedAt: DateTime.now().millisecondsSinceEpoch - 86400000 * 5, // 5 days ago
        lastCheckedAt: DateTime.now().millisecondsSinceEpoch - 3600000 * 2, // 2 hours ago
      ),
      // Sarah's site
      WebsiteModel(
        id: 'site_sarah_techstartup',
        userId: 'user_sarah',
        url: 'techstartup.io',
        niche: 'SaaS',
        dr: 74,
        da: 70,
        traffic: '125k',
        language: 'English',
        country: 'Global',
        verificationType: 'html',
        verificationToken: 'linkloop-site-verification=a1b2c3d4e5f6',
        isVerified: true,
        metricsUpdatedAt: DateTime.now().millisecondsSinceEpoch,
        lastCheckedAt: DateTime.now().millisecondsSinceEpoch,
      ),
      // TechDaily site
      WebsiteModel(
        id: 'site_alex_techdaily',
        userId: 'user_techdaily',
        url: 'TechDaily.com',
        niche: 'Technology',
        dr: 78,
        da: 72,
        traffic: '120k',
        language: 'English',
        country: 'United States',
        verificationType: 'dns',
        verificationToken: 'linkloop-site-verification=tx1234',
        isVerified: true,
        metricsUpdatedAt: DateTime.now().millisecondsSinceEpoch,
        lastCheckedAt: DateTime.now().millisecondsSinceEpoch,
      ),
      // FinanceFlow site
      WebsiteModel(
        id: 'site_jane_financeflow',
        userId: 'user_financeflow',
        url: 'FinanceFlow.io',
        niche: 'Finance',
        dr: 64,
        da: 59,
        traffic: '45k',
        language: 'English',
        country: 'United Kingdom',
        verificationType: 'dns',
        verificationToken: 'linkloop-site-verification=ff5678',
        isVerified: true,
        metricsUpdatedAt: DateTime.now().millisecondsSinceEpoch,
        lastCheckedAt: DateTime.now().millisecondsSinceEpoch,
      ),
      // CoderDaily site
      WebsiteModel(
        id: 'site_david_coderdaily',
        userId: 'user_coderdaily',
        url: 'CoderDaily.dev',
        niche: 'Development',
        dr: 81,
        da: 79,
        traffic: '210k',
        language: 'English',
        country: 'Global',
        verificationType: 'dns',
        verificationToken: 'linkloop-site-verification=cd9012',
        isVerified: true,
        metricsUpdatedAt: DateTime.now().millisecondsSinceEpoch,
        lastCheckedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    ]);

    // Active Exchange between John and Sarah
    final req = ExchangeModel(
      id: 'request_john_sarah',
      senderSiteId: 'site_john_linkloop',
      receiverSiteId: 'site_sarah_techstartup',
      status: 'accepted',
      proposalText: 'Hi Sarah, let\'s exchange backlinks to improve our SaaS and marketing resources visibility.',
      createdAt: DateTime.now().millisecondsSinceEpoch - 3600000 * 3, // 3 hours ago
    );
    exchangeRequests.add(req);

    // Initial messages inside that request
    messages.addAll([
      MessageModel(
        id: 'msg_1',
        requestId: 'request_john_sarah',
        senderId: 'receiver', // Sarah
        body: 'Hi! I reviewed the SEO performance for the new landing page. The metrics are looking solid, but we might need more authoritative backlinks.',
        timestamp: DateTime.now().millisecondsSinceEpoch - 3600000 * 2,
      ),
      MessageModel(
        id: 'msg_2',
        requestId: 'request_john_sarah',
        senderId: 'sender', // John
        body: 'Agreed. I found a great potential partner in the SaaS niche. Check out their stats.',
        timestamp: DateTime.now().millisecondsSinceEpoch - 3600000 + 180000,
      ),
      MessageModel(
        id: 'msg_3',
        requestId: 'request_john_sarah',
        senderId: 'sender', // John
        body: '',
        linkPreview: LinkPreviewModel(
          domain: 'techstartup.io',
          niche: 'SaaS Analytics Platform',
          dr: 74,
          traffic: '125K',
          isRelevance: true,
        ),
        timestamp: DateTime.now().millisecondsSinceEpoch - 3600000 + 240000,
      ),
    ]);
  }
}
