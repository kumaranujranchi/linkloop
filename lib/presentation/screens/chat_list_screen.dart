import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../providers/app_state_providers.dart';
import '../../data/models/exchange_model.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exchanges = ref.watch(exchangeRequestsProvider);
    final user = ref.watch(authProvider);

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white.withOpacity(0.8),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.chat_bubble_outline, color: AppTheme.brandPurple, size: 24),
            const SizedBox(width: 8),
            Text(
              'Outreach Chats',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(exchangeRequestsProvider.notifier).loadExchanges();
        },
        child: exchanges.isEmpty
            ? ListView(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                  const Icon(Icons.search, size: 48, color: AppTheme.outlineVariant),
                  const SizedBox(height: 16),
                  const Text(
                    'No active chats or proposals yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.secondaryText),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48.0),
                    child: ElevatedButton(
                      onPressed: () => context.go('/marketplace'),
                      child: const Text('Find Exchange Partners'),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: exchanges.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final ex = exchanges[index];
                  return _buildChatRow(context, ref, ex, user.id);
                },
              ),
      ),
    );
  }

  Widget _buildChatRow(BuildContext context, WidgetRef ref, ExchangeModel ex, String currentUserId) {
    // Identify partner website
    final isSender = ex.senderSite?.userId == currentUserId;
    final partnerSite = isSender ? ex.receiverSite : ex.senderSite;
    final mySite = isSender ? ex.senderSite : ex.receiverSite;

    if (partnerSite == null || mySite == null) return const SizedBox.shrink();

    // Setup status configuration
    Color statusBg = AppTheme.outlineVariant.withOpacity(0.2);
    Color statusText = AppTheme.secondaryText;
    String statusLabel = ex.status.toUpperCase();

    if (ex.status == 'pending') {
      statusBg = Colors.amber.shade50;
      statusText = Colors.amber.shade800;
      statusLabel = 'PENDING';
    } else if (ex.status == 'accepted') {
      statusBg = AppTheme.brandPurple.withOpacity(0.08);
      statusText = AppTheme.brandPurple;
      statusLabel = 'ACTIVE';
    } else if (ex.status == 'verified') {
      statusBg = AppTheme.successMintBg;
      statusText = AppTheme.successMint;
      statusLabel = 'VERIFIED';
    }

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.push('/chats/${ex.id}');
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Avatar with Online dot indicator
              Stack(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.brandPurple.withOpacity(0.1),
                    radius: 22,
                    child: Text(
                      partnerSite.url[0].toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.brandPurple),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppTheme.successMint,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),

              // Chat text detail
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            partnerSite.url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 15),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: statusText),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isSender ? 'Outreach sent from ${mySite.url}' : 'Received request to list on ${mySite.url}',
                      style: const TextStyle(fontSize: 10, color: AppTheme.secondaryText),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ex.proposalText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppTheme.primaryText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, size: 16, color: AppTheme.outlineVariant),
            ],
          ),
        ),
      ),
    );
  }
}
