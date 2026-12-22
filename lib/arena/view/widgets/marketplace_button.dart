import 'package:autobiz_app/const/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/model/arena_response.dart';
import '../../presentation/notifier/marketplace_websites_provider.dart';
import '../arena_screen.dart';

class MarketplaceButton extends StatelessWidget {
  const MarketplaceButton({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const MarketplaceScreen()),
      ),
      icon: const Icon(Icons.storefront_outlined),
      label: const Text('Marketplace'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}

class MarketplaceScreen extends ConsumerStatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  ConsumerState<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends ConsumerState<MarketplaceScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final websites = ref.watch(marketplaceWebsitesProvider);
    final domains = websites.asData?.value;
    if (domains != null && domains.length == 1) {
      return ArenaScreen(domain: domains.single);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Marketplace')),
      body: websites.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error is ArenaException
                      ? error.message
                      : 'Could not load connected websites.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () => ref.invalidate(marketplaceWebsitesProvider),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
        data: (domains) => domains.isEmpty
            ? const Center(child: Text('No connected websites found.'))
            : ListView(
                padding: const EdgeInsets.all(20),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  Text(
                    'Choose a website',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Select the site you want to manage in Arena.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                            ),
                      hintText: 'Search websites',
                      prefixIcon: const Icon(Icons.search),

                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onChanged: (value) =>
                        setState(() => _query = value.trim().toLowerCase()),
                  ),
                  const SizedBox(height: 12),
                  if (!domains.any(
                    (domain) => domain.toLowerCase().contains(_query),
                  ))
                    const ListTile(title: Text('No matching websites.')),
                  Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (final domain in domains.where(
                          (domain) => domain.toLowerCase().contains(_query),
                        ))
                          ListTile(
                            minVerticalPadding: 12,
                            leading: Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: AppColors.brandWash,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                domain.isEmpty ? '•' : domain[0].toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.link,
                                ),
                              ),
                            ),
                            title: Text(
                              domain,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.arrow_outward_rounded,
                              color: AppColors.link,
                              size: 18,
                            ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ArenaScreen(domain: domain),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
