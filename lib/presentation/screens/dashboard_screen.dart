import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../providers/app_state_providers.dart';
import '../widgets/reputation_gauge.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    ref.watch(myWebsitesProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white.withOpacity(0.8),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.account_tree, color: AppTheme.brandPurple, size: 24),
            const SizedBox(width: 8),
            Text(
              'LinkLoop',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: AppTheme.primaryText),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(myWebsitesProvider.notifier).loadWebsites();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Reputation Card Bento
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Reputation Score',
                                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                        color: AppTheme.secondaryText,
                                        fontSize: 16,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Your domain authority is performing in the top 2% of users this month. Keep up the high-quality exchanges.',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        height: 1.4,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          ReputationGauge(
                            score: user.reputationScore.toDouble(),
                            size: 100,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.brandPurple),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.trending_up, size: 16, color: AppTheme.brandPurple),
                              SizedBox(width: 8),
                              Text('View Analysis', style: TextStyle(color: AppTheme.brandPurple, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Quick Action Card: Add Website
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.brandPurple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.add, color: AppTheme.brandPurple),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Register Property',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Add your domains to verify ownership and metrics.',
                              style: TextStyle(fontSize: 12, color: AppTheme.secondaryText),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward, color: AppTheme.brandPurple),
                        onPressed: () => context.push('/add-website'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Stats Grid (2 columns)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.45,
                children: [
                  _buildStatCard(
                    context,
                    title: 'ACTIVE EXCHANGES',
                    value: '12',
                    icon: Icons.repeat,
                    iconColor: AppTheme.brandPurple,
                    subtext: '+2 this week',
                    subtextColor: AppTheme.successMint,
                  ),
                  _buildStatCard(
                    context,
                    title: 'PENDING',
                    value: '3',
                    icon: Icons.schedule,
                    iconColor: AppTheme.outline,
                    subtext: 'Requires action',
                    subtextColor: AppTheme.secondaryText,
                  ),
                  _buildStatCard(
                    context,
                    title: 'VERIFIED LINKS',
                    value: '45',
                    icon: Icons.check_circle_outline,
                    iconColor: AppTheme.successMint,
                    subtext: '+15% vs last mo',
                    subtextColor: AppTheme.successMint,
                  ),
                  _buildStatCard(
                    context,
                    title: 'EST. TRAFFIC',
                    value: '250k',
                    icon: Icons.bar_chart,
                    iconColor: AppTheme.brandIndigo,
                    subtext: 'Est. monthly',
                    subtextColor: AppTheme.secondaryText,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Recent Activity Section
              Text(
                'Recent Activity',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  children: [
                    _buildActivityItem(
                      context,
                      dotColor: AppTheme.successMint,
                      title: 'New backlink verified on Forbes.com',
                      subtitle: 'DA: 94 • Dofollow • Just now',
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _buildActivityItem(
                      context,
                      dotColor: AppTheme.brandPurple,
                      title: 'Exchange requested by TechCrunch',
                      subtitle: 'DA: 92 • Pending your approval • 2h ago',
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _buildActivityItem(
                      context,
                      dotColor: AppTheme.outlineVariant,
                      title: 'Link broken detected on Medium.com',
                      subtitle: 'DA: 95 • Nofollow • 1 day ago',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.brandPurple,
        shape: const CircleBorder(),
        onPressed: () => context.push('/add-website'),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required String subtext,
    required Color subtextColor,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.secondaryText, letterSpacing: 0.5),
                  ),
                ),
                Icon(icon, color: iconColor, size: 16),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24, height: 1.1),
                ),
                const SizedBox(height: 4),
                Text(
                  subtext,
                  style: TextStyle(fontSize: 9, color: subtextColor, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(
    BuildContext context, {
    required Color dotColor,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      leading: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dotColor,
          boxShadow: [
            BoxShadow(
              color: dotColor.withOpacity(0.4),
              blurRadius: 4,
              spreadRadius: 1,
            )
          ],
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.primaryText),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Text(
          subtitle,
          style: const TextStyle(fontSize: 10, color: AppTheme.secondaryText),
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 14, color: AppTheme.outlineVariant),
      onTap: () {},
    );
  }
}


