import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../providers/app_state_providers.dart';

class AddWebsiteScreen extends ConsumerStatefulWidget {
  const AddWebsiteScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AddWebsiteScreen> createState() => _AddWebsiteScreenState();
}

class _AddWebsiteScreenState extends ConsumerState<AddWebsiteScreen> {
  int _currentStep = 1; // Step 1: Input details, Step 2: Verification instructions
  final _formKey = GlobalKey<FormState>();
  
  final _urlController = TextEditingController();
  String _selectedNiche = 'B2B SaaS';
  String _selectedLanguage = 'English (US)';
  String _selectedCountry = 'United States';
  String _verificationType = 'dns'; // 'dns' | 'meta' | 'html'
  
  String? _addedSiteId;
  String _verificationToken = '';

  final List<String> _niches = ['B2B SaaS', 'Technology', 'Finance', 'Health', 'Travel', 'Real Estate'];
  final List<String> _languages = ['English (US)', 'English (UK)', 'Spanish', 'German', 'French'];
  final List<String> _countries = ['United States', 'United Kingdom', 'Canada', 'Australia', 'Germany', 'Spain'];

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _submitStep1() async {
    if (!_formKey.currentState!.validate()) return;
    
    final cleanUrl = _urlController.text.trim().replaceAll('https://', '').replaceAll('http://', '');
    
    // Call add website mutation
    final success = await ref.read(myWebsitesProvider.notifier).addWebsite(
      cleanUrl,
      _selectedNiche,
      _selectedLanguage,
      _selectedCountry,
      _verificationType,
    );

    if (success) {
      // Fetch the newly added site from list to retrieve token and ID
      final mySites = ref.read(myWebsitesProvider);
      final addedSite = mySites.firstWhere((s) => s.url == cleanUrl);
      
      setState(() {
        _addedSiteId = addedSite.id;
        _verificationToken = addedSite.verificationToken;
        _currentStep = 2;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add website. Please try again.')),
      );
    }
  }

  Future<void> _verifyNow() async {
    if (_addedSiteId == null) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppTheme.brandPurple),
                SizedBox(height: 16),
                Text('Checking DNS records...', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );

    final success = await ref.read(myWebsitesProvider.notifier).verifyOwnership(_addedSiteId!);
    
    Navigator.pop(context); // Dismiss loading dialog

    if (success) {
      ref.read(marketplaceProvider.notifier).loadMarketplace();
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: AppTheme.successMint),
              SizedBox(width: 8),
              Text('Ownership Verified!'),
            ],
          ),
          content: Text('Your domain ${_urlController.text} was verified successfully. DA and Spam metrics are now active.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Dismiss dialog
                context.go('/dashboard'); // Go back to dashboard
              },
              child: const Text('Go to Dashboard'),
            )
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification failed. DNS records might still be propagating.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Property', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Step indicator
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    _buildStepBadge(step: 1, active: _currentStep >= 1, completed: _currentStep > 1),
                    const SizedBox(width: 8),
                    const Text('Domain Details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const Expanded(child: Divider(indent: 12, endIndent: 12, color: AppTheme.outlineVariant)),
                    _buildStepBadge(step: 2, active: _currentStep == 2, completed: false),
                    const SizedBox(width: 8),
                    const Text('Verification', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (_currentStep == 1) _buildStep1Form() else _buildStep2Form(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepBadge({required int step, required bool active, required bool completed}) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed
            ? AppTheme.successMint
            : active
                ? AppTheme.brandPurple
                : AppTheme.outlineVariant,
      ),
      child: Center(
        child: completed
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : Text(
                '$step',
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildStep1Form() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Domain Configuration', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 16)),
              const SizedBox(height: 16),

              // URL Field
              Text('Property URL', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _urlController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.language, size: 18),
                  hintText: 'e.g. linkloop.io',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your website domain';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Niche Field
              Text('Primary Niche', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              _buildDropdown(
                value: _selectedNiche,
                items: _niches,
                onChanged: (val) => setState(() => _selectedNiche = val!),
              ),
              const SizedBox(height: 16),

              // Language Field
              Text('Language Target', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              _buildDropdown(
                value: _selectedLanguage,
                items: _languages,
                onChanged: (val) => setState(() => _selectedLanguage = val!),
              ),
              const SizedBox(height: 16),

              // Country Field
              Text('Target Country', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              _buildDropdown(
                value: _selectedCountry,
                items: _countries,
                onChanged: (val) => setState(() => _selectedCountry = val!),
              ),
              const SizedBox(height: 16),

              // Verification Method Selector
              Text('Verification Method', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildRadioTile(
                      label: 'DNS TXT',
                      value: 'dns',
                      groupValue: _verificationType,
                      onChanged: (val) => setState(() => _verificationType = val!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildRadioTile(
                      label: 'HTML Meta',
                      value: 'meta',
                      groupValue: _verificationType,
                      onChanged: (val) => setState(() => _verificationType = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Next CTA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitStep1,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Continue to Verification'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep2Form() {
    return Column(
      children: [
        // Summary list details
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Domain Details', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 15)),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 16, color: AppTheme.brandPurple),
                      onPressed: () => setState(() => _currentStep = 1),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildSummaryText('URL', _urlController.text),
                    const SizedBox(width: 8),
                    _buildSummaryText('Niche', _selectedNiche),
                    const SizedBox(width: 8),
                    _buildSummaryText('Language', _selectedLanguage),
                  ],
                )
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // DNS configuration instructions
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.verified_user_outlined, color: AppTheme.brandPurple, size: 20),
                    SizedBox(width: 8),
                    Text('Verify Ownership', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Follow these instructions to verify ownership of ${_urlController.text}:',
                  style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText),
                ),
                const SizedBox(height: 12),
                const Text('1. Log in to your domain registrar (GoDaddy, Namecheap, Cloudflare, etc.)', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                const Text('2. Go to DNS Management Settings.', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                const Text('3. Add a new TXT record with these parameters:', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 12),

                // Table grid of data to copy
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      _buildConfigRow('Record Type', 'TXT'),
                      const Divider(height: 12),
                      _buildConfigRow('Name / Host', '@'),
                      const Divider(height: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Value / Text Content', style: TextStyle(fontSize: 9, color: AppTheme.secondaryText, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryText,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _verificationToken,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () {
                                    Clipboard.setData(ClipboardData(text: _verificationToken));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Verification value copied to clipboard!')),
                                    );
                                  },
                                  child: const Icon(Icons.content_copy, color: AppTheme.outlineVariant, size: 14),
                                )
                              ],
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Info footer text
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.brandIndigo.withOpacity(0.8), size: 16),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'DNS changes usually propagate within minutes, but can take up to 48 hours depending on your registrar. Ensure it matches exactly.',
                        style: TextStyle(fontSize: 9, color: AppTheme.secondaryText, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Verify CTA Action Buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.go('/dashboard'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: AppTheme.outlineVariant),
                ),
                child: const Text('Verify Later', style: TextStyle(color: AppTheme.primaryText)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _verifyNow,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bolt_outlined, size: 16),
                    SizedBox(width: 6),
                    Text('Verify Now'),
                  ],
                ),
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.background,
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((val) {
            return DropdownMenuItem<String>(
              value: val,
              child: Text(val, style: const TextStyle(fontSize: 14)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildRadioTile({
    required String label,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    final bool active = value == groupValue;
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: active ? AppTheme.brandPurple.withOpacity(0.05) : AppTheme.background,
          border: Border.all(color: active ? AppTheme.brandPurple : AppTheme.outlineVariant.withOpacity(0.5), width: active ? 1.5 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.bold : FontWeight.w500)),
            Icon(
              active ? Icons.radio_button_checked : Icons.radio_button_off,
              color: active ? AppTheme.brandPurple : AppTheme.outlineVariant,
              size: 18,
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryText(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(), style: const TextStyle(fontSize: 8, color: AppTheme.secondaryText, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryText)),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigRow(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.secondaryText, fontWeight: FontWeight.bold)),
        Text(val, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryText)),
      ],
    );
  }
}
