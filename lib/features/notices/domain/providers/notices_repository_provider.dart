import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/notices_repository.dart';

final noticesRepositoryProvider = Provider<NoticesRepository>(
  (ref) => throw StateError('NoticesRepository must be overridden in main.'),
  retry: (retryCount, error) => null,
);
