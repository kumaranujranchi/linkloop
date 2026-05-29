import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../providers/app_state_providers.dart';
import '../../data/models/message_model.dart';
import '../../data/models/exchange_model.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String requestId;

  const ChatScreen({
    Key? key,
    required this.requestId,
  }) : super(key: key);

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isVerifying = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    final body = _messageController.text.trim();
    if (body.isEmpty) return;

    _messageController.clear();
    await ref.read(chatMessagesProvider(widget.requestId).notifier).sendMessage(body);
    
    // Scroll down
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  Future<void> _runBacklinkVerification(ExchangeModel ex) async {
    setState(() => _isVerifying = true);
    
    // Trigger link verification action (runs mock checker offline or server-side scraper online)
    final success = await ref.read(exchangeRequestsProvider.notifier).verifyLink(widget.requestId);
    
    setState(() => _isVerifying = false);
    
    if (success) {
      // Add automated chat notification message
      await ref.read(chatMessagesProvider(widget.requestId).notifier).sendMessage(
        'System: Backlink verified successfully! Reciprocal check passed. Both accounts rewarded +2 Reputation.',
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Backlink validated! Reputation updated.'),
          backgroundColor: AppTheme.successMint,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification failed! Ensure reciprocal links are placed correctly.'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider(widget.requestId));
    final exchanges = ref.watch(exchangeRequestsProvider);
    
    final ExchangeModel? ex = exchanges.firstWhere(
      (e) => e.id == widget.requestId,
      orElse: () => ExchangeModel(id: '', senderSiteId: '', receiverSiteId: '', status: 'pending', proposalText: '', createdAt: 0),
    );

    final user = ref.watch(authProvider);

    if (user == null || ex == null || ex.id.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isSender = ex.senderSite?.userId == user.id;
    final partnerSite = isSender ? ex.receiverSite : ex.senderSite;

    if (partnerSite == null) {
      return const Scaffold(body: Center(child: Text('Partner info missing')));
    }

    // Schedule scroll
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.brandPurple.withOpacity(0.1),
                  radius: 18,
                  child: Text(
                    partnerSite.url[0].toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.brandPurple),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppTheme.successMint,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  partnerSite.url,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primaryText),
                ),
                const Text(
                  'Online',
                  style: TextStyle(fontSize: 10, color: AppTheme.successMint, fontWeight: FontWeight.w500),
                ),
              ],
            )
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 20),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, size: 20),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Banner for live status validation
          if (ex.status == 'accepted')
            Container(
              color: AppTheme.brandPurple.withOpacity(0.06),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.link, color: AppTheme.brandPurple, size: 18),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exchange Approved',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.primaryText),
                        ),
                        Text(
                          'Press verify once links are live.',
                          style: TextStyle(fontSize: 10, color: AppTheme.secondaryText),
                        ),
                      ],
                    ),
                  ),
                  _isVerifying
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.brandPurple),
                        )
                      : ElevatedButton(
                          onPressed: () => _runBacklinkVerification(ex),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: Size.zero,
                            backgroundColor: AppTheme.brandPurple,
                          ),
                          child: const Text('Verify Link', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        )
                ],
              ),
            ),
          
          if (ex.status == 'pending' && !isSender)
            Container(
              color: Colors.amber.shade50,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.amber.shade800, size: 18),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Do you accept this exchange request?',
                      style: TextStyle(fontSize: 11, color: AppTheme.primaryText, fontWeight: FontWeight.w500),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      await ref.read(exchangeRequestsProvider.notifier).updateStatus(widget.requestId, 'accepted');
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      backgroundColor: AppTheme.brandPurple,
                    ),
                    child: const Text('Accept', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

          // Message log feed
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                
                // Show date divider for first element
                final bool showDate = index == 0;
                
                return Column(
                  children: [
                    if (showDate)
                      Center(
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16.0),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Today',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppTheme.secondaryText),
                          ),
                        ),
                      ),
                    
                    if (msg.body.startsWith('System:'))
                      _buildSystemMessage(msg.body)
                    else
                      _buildMessageBubble(context, msg),
                  ],
                );
              },
            ),
          ),

          // Input text fields
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: AppTheme.secondaryText),
                  onPressed: () {},
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: TextStyle(color: AppTheme.secondaryText.withOpacity(0.6)),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.emoji_emotions_outlined, color: AppTheme.secondaryText),
                  onPressed: () {},
                ),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppTheme.brandPurple,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSystemMessage(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 12.0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.successMintBg,
        border: Border.all(color: AppTheme.successMint.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline, color: AppTheme.successMint, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text.replaceFirst('System: ', ''),
              style: const TextStyle(fontSize: 11, color: AppTheme.successMint, fontWeight: FontWeight.w500, height: 1.4),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, MessageModel msg) {
    final bool isMe = msg.senderId == 'sender';
    
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4.0),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.brandPurple : AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg.body.isNotEmpty)
              Text(
                msg.body,
                style: TextStyle(
                  color: isMe ? Colors.white : AppTheme.primaryText,
                  fontSize: 13.5,
                  height: 1.3,
                ),
              ),
            
            // Nested Link Preview Card
            if (msg.linkPreview != null) _buildLinkPreviewCard(context, msg.linkPreview!, isMe),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkPreviewCard(BuildContext context, LinkPreviewModel lp, bool isMe) {
    final Color textColor = isMe ? Colors.white : AppTheme.primaryText;
    final Color subTextColor = isMe ? Colors.white70 : AppTheme.secondaryText;

    return Container(
      margin: const EdgeInsets.only(top: 8.0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMe ? Colors.white.withOpacity(0.12) : AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMe ? Colors.white.withOpacity(0.2) : AppTheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.language, color: AppTheme.brandPurple, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lp.domain,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor),
                    ),
                    Text(
                      lp.niche,
                      style: TextStyle(fontSize: 10, color: subTextColor),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isMe ? Colors.white.withOpacity(0.1) : AppTheme.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Domain Rating', style: TextStyle(fontSize: 8, color: subTextColor)),
                      const SizedBox(height: 2),
                      Text('${lp.dr}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isMe ? Colors.white.withOpacity(0.1) : AppTheme.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Est. Traffic', style: TextStyle(fontSize: 8, color: subTextColor)),
                      const SizedBox(height: 2),
                      Text(lp.traffic, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.successMint.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'High Relevance',
              style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppTheme.successMint),
            ),
          )
        ],
      ),
    );
  }
}
