import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../providers/app_state_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _urlController;
  bool _isEditingUrl = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: ref.read(convexUrlProvider));
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _toggleBackendMode(bool isMock) {
    ref.read(backendModeProvider.notifier).state = isMock;
    
    // Refresh datasets based on selection
    ref.read(myWebsitesProvider.notifier).loadWebsites();
    ref.read(marketplaceProvider.notifier).loadMarketplace();
    ref.read(exchangeRequestsProvider.notifier).loadExchanges();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isMock ? 'Switched to offline Mock Database.' : 'Switched to live Convex Backend Cloud.'),
        backgroundColor: isMock ? AppTheme.brandIndigo : AppTheme.brandPurple,
      ),
    );
  }

  void _saveConvexUrl() {
    ref.read(convexUrlProvider.notifier).state = _urlController.text.trim();
    setState(() => _isEditingUrl = false);
    
    if (!ref.read(backendModeProvider)) {
      // Reload live data with new URL
      ref.read(myWebsitesProvider.notifier).loadWebsites();
      ref.read(marketplaceProvider.notifier).loadMarketplace();
      ref.read(exchangeRequestsProvider.notifier).loadExchanges();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Convex Endpoint URL updated successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final isMock = ref.watch(backendModeProvider);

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
            const Icon(Icons.person_outline, color: AppTheme.brandPurple, size: 24),
            const SizedBox(width: 8),
            Text(
              'My Profile',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User card profile bento
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.brandPurple.withOpacity(0.1),
                      child: Text(
                        user.name[0].toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: AppTheme.brandPurple),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18),
                          ),
                          Text(
                            user.email,
                            style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.brandPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${user.subscriptionTier.toUpperCase()} PLAN',
                              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.brandPurple),
                            ),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // User stats row
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSimpleStat(
                        context,
                        label: 'EXCHANGES',
                        value: '${user.successfulExchanges}',
                      ),
                    ),
                    Container(width: 1, height: 28, color: AppTheme.outlineVariant),
                    Expanded(
                      child: _buildSimpleStat(
                        context,
                        label: 'REPUTATION',
                        value: '${user.reputationScore}%',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Configuration settings Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                'System Configuration',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryText),
              ),
            ),
            const SizedBox(height: 10),

            // Backend toggle tile
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.storage, color: AppTheme.brandPurple, size: 20),
                            SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Local Mock Database', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Text('Run app offline without servers', style: TextStyle(fontSize: 10, color: AppTheme.secondaryText)),
                              ],
                            ),
                          ],
                        ),
                        Switch(
                          value: isMock,
                          activeColor: AppTheme.brandPurple,
                          onChanged: _toggleBackendMode,
                        )
                      ],
                    ),
                    const Divider(height: 20),
                    
                    // Convex URL configurations
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.cloud_outlined, color: AppTheme.brandIndigo, size: 20),
                            SizedBox(width: 12),
                            Text('Convex Server Endpoint', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                        if (!_isEditingUrl)
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 16, color: AppTheme.brandPurple),
                            onPressed: () => setState(() => _isEditingUrl = true),
                          )
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_isEditingUrl)
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _urlController,
                              style: const TextStyle(fontSize: 13),
                              decoration: const InputDecoration(
                                hintText: 'https://xxx-xxx.convex.site',
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.check, color: AppTheme.successMint),
                            onPressed: _saveConvexUrl,
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: AppTheme.errorRed),
                            onPressed: () {
                              _urlController.text = ref.read(convexUrlProvider);
                              setState(() => _isEditingUrl = false);
                            },
                          ),
                        ],
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(left: 32.0),
                        child: Text(
                          _urlController.text,
                          style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppTheme.secondaryText),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorRed,
                ),
                onPressed: () {
                  ref.read(authProvider.notifier).signOut();
                  context.go('/login');
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 8),
                    Text('Sign Out'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleStat(BuildContext context, {required String label, required String value}) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.secondaryText, letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20, height: 1.1),
        ),
      ],
    );
  }
}
