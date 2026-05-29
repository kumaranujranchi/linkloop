import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../providers/app_state_providers.dart';
import '../../data/models/website_model.dart';

class MarketplaceScreen extends ConsumerStatefulWidget {
  const MarketplaceScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends ConsumerState<MarketplaceScreen> {
  final _searchController = TextEditingController();
  String _selectedNiche = 'All';
  int? _minDr;
  String _selectedLanguage = 'All';

  final List<String> _niches = ['All', 'Technology', 'SaaS', 'Finance', 'Development', 'Marketing'];
  final List<String> _languages = ['All', 'English', 'Spanish', 'German', 'Global'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    ref.read(marketplaceProvider.notifier).loadMarketplace(
          niche: _selectedNiche == 'All' ? null : _selectedNiche,
          minDr: _minDr,
          language: _selectedLanguage == 'All' ? null : _selectedLanguage,
        );
  }

  void _showExchangeRequestSheet(WebsiteModel targetSite) {
    final mySites = ref.read(myWebsitesProvider).where((w) => w.isVerified).toList();
    
    if (mySites.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add and verify ownership of a website first.')),
      );
      return;
    }

    WebsiteModel selectedMySite = mySites.first;
    final proposalController = TextEditingController(
      text: 'Hi! Let\'s exchange backlinks. I have a high-authority site in the B2B SaaS niche. Let\'s coordinate placements.',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                top: 24,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Request Link Exchange',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Submit an outreach request to place a backlink on ${targetSite.url}.',
                    style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText),
                  ),
                  const SizedBox(height: 20),

                  // Select Property
                  Text(
                    'Select Your Domain To Link From',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.outlineVariant),
                      borderRadius: BorderRadius.circular(12),
                      color: AppTheme.background,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<WebsiteModel>(
                        value: selectedMySite,
                        isExpanded: true,
                        items: mySites.map((site) {
                          return DropdownMenuItem<WebsiteModel>(
                            value: site,
                            child: Text('${site.url} (DR: ${site.dr})', style: const TextStyle(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setModalState(() => selectedMySite = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Proposal details
                  Text(
                    'Outreach Proposal Message',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: proposalController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Enter your proposal terms and target anchors...',
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Submit CTA
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        final requestId = await ref.read(exchangeRequestsProvider.notifier).requestExchange(
                              selectedMySite.id,
                              targetSite.id,
                              proposalController.text,
                            );
                        if (requestId != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Exchange request sent to ${targetSite.url}!'),
                              action: SnackBarAction(
                                label: 'Open Chat',
                                textColor: Colors.white,
                                onPressed: () {
                                  // Navigate to chat
                                  ref.read(exchangeRequestsProvider.notifier).loadExchanges();
                                  context.push('/chats/$requestId');
                                },
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text('Send Proposal'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final marketplaceSites = ref.watch(marketplaceProvider);
    
    // Simple filter search
    final query = _searchController.text.toLowerCase();
    final filteredList = marketplaceSites.where((s) {
      return s.url.toLowerCase().contains(query) || s.niche.toLowerCase().contains(query);
    }).toList();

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
              'Marketplace',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Sticky Search & Filter Chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              children: [
                // Search bar input
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() {}),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, color: AppTheme.secondaryText, size: 20),
                    hintText: 'Search domains, niches...',
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),

                // Horizontal filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Filter icon
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.tune, size: 14, color: AppTheme.secondaryText),
                      ),
                      const SizedBox(width: 8),

                      // Niche chip dropdown
                      _buildFilterSelector(
                        label: _selectedNiche == 'All' ? 'Niche' : 'Niche: $_selectedNiche',
                        active: _selectedNiche != 'All',
                        onTap: () => _showFilterOptionsSheet(
                          title: 'Filter by Niche',
                          options: _niches,
                          currentValue: _selectedNiche,
                          onSelected: (val) {
                            setState(() => _selectedNiche = val);
                            _applyFilters();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),

                      // DR Range chip
                      _buildFilterSelector(
                        label: _minDr == null ? 'DR Range' : 'DR: $_minDr+',
                        active: _minDr != null,
                        onTap: () => _showDrSelectorSheet(),
                      ),
                      const SizedBox(width: 8),

                      // Language chip
                      _buildFilterSelector(
                        label: _selectedLanguage == 'All' ? 'Language' : 'Lang: $_selectedLanguage',
                        active: _selectedLanguage != 'All',
                        onTap: () => _showFilterOptionsSheet(
                          title: 'Filter by Language',
                          options: _languages,
                          currentValue: _selectedLanguage,
                          onSelected: (val) {
                            setState(() => _selectedLanguage = val);
                            _applyFilters();
                          },
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
          
          // Site Listing
          Expanded(
            child: filteredList.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search, size: 48, color: AppTheme.outlineVariant),
                        SizedBox(height: 16),
                        Text('No properties found matching criteria.', style: TextStyle(color: AppTheme.secondaryText)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final site = filteredList[index];
                      return _buildMarketCard(context, site);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSelector({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.brandPurple.withOpacity(0.08) : Colors.white,
          border: Border.all(
            color: active ? AppTheme.brandPurple : AppTheme.outlineVariant,
            width: active ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.bold : FontWeight.w500,
                color: active ? AppTheme.brandPurple : AppTheme.primaryText,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.expand_more,
              size: 12,
              color: active ? AppTheme.brandPurple : AppTheme.secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterOptionsSheet({
    required String title,
    required List<String> options,
    required String currentValue,
    required Function(String) onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: options.map((opt) {
                    final isSel = opt == currentValue;
                    return ListTile(
                      title: Text(opt, style: TextStyle(fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                      trailing: isSel ? const Icon(Icons.check, color: AppTheme.brandPurple) : null,
                      onTap: () {
                        onSelected(opt);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDrSelectorSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
      ),
      builder: (context) {
        final options = [
          {'label': 'Any', 'value': null},
          {'label': 'DR 40+', 'value': 40},
          {'label': 'DR 50+', 'value': 50},
          {'label': 'DR 60+', 'value': 60},
          {'label': 'DR 70+', 'value': 70},
        ];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Minimum Domain Rating (DR)',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ListView(
                shrinkWrap: true,
                children: options.map((opt) {
                  final isSel = opt['value'] == _minDr;
                  return ListTile(
                    title: Text(opt['label'] as String, style: TextStyle(fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                    trailing: isSel ? const Icon(Icons.check, color: AppTheme.brandPurple) : null,
                    onTap: () {
                      setState(() => _minDr = opt['value'] as int?);
                      _applyFilters();
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMarketCard(BuildContext context, WebsiteModel site) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showExchangeRequestSheet(site),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header line
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      // Site icon circle
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3)),
                        ),
                        child: const Icon(Icons.language, color: AppTheme.brandPurple, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            site.url,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.label_outline, size: 10, color: AppTheme.secondaryText),
                              const SizedBox(width: 4),
                              Text(site.niche, style: const TextStyle(fontSize: 11, color: AppTheme.secondaryText)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Verified badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.successMintBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.successMint.withOpacity(0.2)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check, size: 10, color: AppTheme.successMint),
                            SizedBox(width: 2),
                            Text('Verified', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.successMint)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Gold star for high reputation
                      if (site.dr >= 70)
                        const Icon(Icons.workspace_premium, color: AppTheme.ratingAmber, size: 18),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 16),

              // Metrics table
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3)),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text('DR', style: TextStyle(fontSize: 9, color: AppTheme.secondaryText, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text('${site.dr}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primaryText)),
                        ],
                      ),
                    ),
                    Container(height: 24, width: 1, color: AppTheme.outlineVariant.withOpacity(0.3)),
                    Expanded(
                      child: Column(
                        children: [
                          const Text('DA', style: TextStyle(fontSize: 9, color: AppTheme.secondaryText, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text('${site.da}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primaryText)),
                        ],
                      ),
                    ),
                    Container(height: 24, width: 1, color: AppTheme.outlineVariant.withOpacity(0.3)),
                    Expanded(
                      child: Column(
                        children: [
                          const Text('TRAFFIC', style: TextStyle(fontSize: 9, color: AppTheme.secondaryText, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(site.traffic, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primaryText)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
