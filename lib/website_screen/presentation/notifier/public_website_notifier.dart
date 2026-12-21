import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/public_website_request.dart';
import '../repository/public_website_repository.dart';

final publicWebsiteProvider = FutureProvider.autoDispose
    .family<Object?, PublicWebsiteRequest>((ref, request) {
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(publicWebsiteRepositoryProvider)
          .fetch(request, cancelToken: cancelToken);
    });
