import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_request.dart';
import 'package:autobiz_app/website_screen/presentation/repository/get_connected_website_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/arena_response.dart';

final marketplaceWebsitesProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  final response = await ref
      .watch(getConnectedWebsiteRepositoryProvider)
      .getConnectedWebsite(
        GetConnectedWebsiteRequest(
          process: 'au_mobile_website',
          cmd: 'get_connected_website',
        ),
      );
  final websites = response.data;
  final message = (websites?.serverMessage ?? response.serverMessage ?? '')
      .trim();
  if (websites == null ||
      (websites.status == false &&
          (websites.data?.isEmpty ?? true) &&
          message.toLowerCase() != 'no connected website found')) {
    throw ArenaException(
      message.isEmpty ? 'Could not load connected websites.' : message,
    );
  }

  return <String>{
    for (final website in websites.data ?? [])
      if (website.domainUrl?.trim().toLowerCase() case final domain?)
        if (domain.isNotEmpty) domain,
  }.toList();
});
