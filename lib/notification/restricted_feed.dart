import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final restrictedFeedProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final response = await ref
          .watch(apiDioProvider)
          .post<Map<String, dynamic>>(
            autobizMobileEndpoint,
            data: {'process': 'au_mobile_auth', 'cmd': 'get_push_feed'},
          );
      final body = response.data;
      final data = body?['data'];
      if (body?['status'] != true ||
          data is! Map ||
          data['notifications'] is! List) {
        throw const FormatException('Unable to load notifications.');
      }
      return (data['notifications'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    });

class RestrictedFeed extends ConsumerWidget {
  const RestrictedFeed({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(restrictedFeedProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(restrictedFeedProvider),
          ),
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(localStorageProvider).clearSession();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: feed.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(restrictedFeedProvider),
              child: const Text('Could not load notifications. Tap to retry.'),
            ),
          ),
          data: (items) => items.isEmpty
              ? const Center(child: Text('No notifications yet.'))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final item = items[i];
                    return ListTile(
                      title: Text(item['title']?.toString() ?? 'Notification'),
                      subtitle: Text(
                        [
                          item['body'],
                          item['created_at'],
                        ].whereType<String>().join('\n'),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
