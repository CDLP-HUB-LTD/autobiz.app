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
      label: const Text('Market place'),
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
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final websites = ref.watch(marketplaceWebsitesProvider);
    final domains = websites.asData?.value;
    if (domains != null && domains.length == 1) {
      return ArenaScreen(domain: domains.single);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Market place')),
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
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Choose a website',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search websites',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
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
                  for (final domain in domains.where(
                    (domain) => domain.toLowerCase().contains(_query),
                  ))
                    Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.language,
                          color: AppColors.primary,
                        ),
                        title: Text(domain),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ArenaScreen(domain: domain),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
