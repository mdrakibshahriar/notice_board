import 'package:go_router/go_router.dart';

import '../features/notices/presentation/notices_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      name: 'notices',
      builder: (context, state) => const NoticesScreen(),
    ),
  ],
);
