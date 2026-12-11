import 'package:go_router/go_router.dart';
import 'package:notice_board/features/notices/domain/entities/notice.dart';
import 'package:notice_board/features/notices/presentation/widgets/detailed_notice.dart';

import '../features/notices/presentation/pages/notices_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      name: 'notices',
      builder: (context, state) => const NoticesScreen(),
      routes: [
        GoRoute(
          path: 'notice',
          name: 'detailed_notice',
          builder: (context, state) {
            final notice = state.extra as Notice;
            return DetailedNotice(notice: notice);
          },
        ),
      ],
    ),
  ],
);
