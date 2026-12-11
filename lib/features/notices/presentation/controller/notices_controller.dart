import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/providers/notices_repository_provider.dart';
import '../../domain/value_objects/notice_filter.dart';
import '../state/notices_view_state.dart';

part 'notices_controller.g.dart';

Duration? noNoticesRetry(int retryCount, Object error) => null;

@Riverpod(keepAlive: true, retry: noNoticesRetry)
class NoticesController extends _$NoticesController {
  final Set<String> _pendingReadIds = {};
  final Set<String> _locallyReadIds = {};

  @override
  Future<NoticesViewState> build() async {
    final feed = await ref.watch(noticesRepositoryProvider).getNotices();
    return NoticesViewState(feed: feed);
  }

  Future<void> retry() async {
    state = const AsyncLoading<NoticesViewState>();
    state = await AsyncValue.guard(() async {
      final feed = await ref.read(noticesRepositoryProvider).getNotices();
      return NoticesViewState(feed: feed);
    });
  }

  Future<bool> refresh() async {
    final previous = state;
    if (previous.isLoading || !previous.hasValue) {
      return false;
    }

    try {
      final feed = await ref.read(noticesRepositoryProvider).getNotices();
      final current = state.value ?? previous.requireValue;
      final mergedFeed = feed.copyWith(
        notices: feed.notices
            .map(
              (notice) =>
                  _pendingReadIds.contains(notice.id) ||
                      _locallyReadIds.contains(notice.id)
                  ? notice.copyWith(isRead: true)
                  : notice,
            )
            .toList(),
      );
      state = AsyncData(current.copyWith(feed: mergedFeed));
      return true;
    } catch (error) {
      state = AsyncData(state.value ?? previous.requireValue);
      return false;
    }
  }

  void selectFilter(NoticeFilter filter) {
    final current = state.value;
    if (current == null || current.selectedFilter == filter) {
      return;
    }

    state = AsyncData(current.copyWith(selectedFilter: filter));
  }

  Future<bool> markRead(String noticeId) async {
    NoticesViewState? current = state.value;
    if (current == null) {
      try {
        current = await future;
      } catch (_) {
        return false;
      }
    }

    if (current.isMarkingAllRead) {
      return true;
    }

    final noticeExists = current.feed.notices.any(
      (notice) => notice.id == noticeId,
    );
    if (!noticeExists) {
      return false;
    }
    if (_pendingReadIds.contains(noticeId)) {
      return true;
    }
    if (current.feed.notices
        .firstWhere((notice) => notice.id == noticeId)
        .isRead) {
      return true;
    }

    _pendingReadIds.add(noticeId);
    state = AsyncData(
      _withReadFlag(
        current,
        noticeId,
        true,
      ).copyWith(hasPendingReadSaves: true),
    );

    try {
      await ref.read(noticesRepositoryProvider).markRead(noticeId);
      _locallyReadIds.add(noticeId);
      return true;
    } catch (_) {
      _locallyReadIds.remove(noticeId);
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(_withReadFlag(latest, noticeId, false));
      }
      return false;
    } finally {
      _pendingReadIds.remove(noticeId);
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(
          latest.copyWith(hasPendingReadSaves: _pendingReadIds.isNotEmpty),
        );
      }
    }
  }

  Future<bool> markAllRead() async {
    NoticesViewState? current = state.value;
    if (current == null) {
      try {
        current = await future;
      } catch (_) {
        return false;
      }
    }

    if (current.isMarkingAllRead || current.hasPendingReadSaves) {
      return false;
    }

    final unreadIds = current.feed.notices
        .where((notice) => !notice.isRead)
        .map((notice) => notice.id)
        .toSet();
    if (unreadIds.isEmpty) {
      return true;
    }

    _pendingReadIds.addAll(unreadIds);
    state = AsyncData(
      _withReadFlags(
        current,
        unreadIds,
        true,
      ).copyWith(isMarkingAllRead: true, hasPendingReadSaves: true),
    );

    try {
      await ref.read(noticesRepositoryProvider).markAllRead();
      _locallyReadIds.addAll(unreadIds);
      return true;
    } catch (_) {
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(_withReadFlags(latest, unreadIds, false));
      }
      return false;
    } finally {
      _pendingReadIds.removeAll(unreadIds);
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(
          latest.copyWith(
            isMarkingAllRead: false,
            hasPendingReadSaves: _pendingReadIds.isNotEmpty,
          ),
        );
      }
    }
  }

  NoticesViewState _withReadFlags(
    NoticesViewState viewState,
    Set<String> noticeIds,
    bool isRead,
  ) {
    final notices = viewState.feed.notices
        .map(
          (notice) => noticeIds.contains(notice.id)
              ? notice.copyWith(isRead: isRead)
              : notice,
        )
        .toList();
    return viewState.copyWith(feed: viewState.feed.copyWith(notices: notices));
  }

  NoticesViewState _withReadFlag(
    NoticesViewState viewState,
    String noticeId,
    bool isRead,
  ) {
    final notices = viewState.feed.notices
        .map(
          (notice) =>
              notice.id == noticeId ? notice.copyWith(isRead: isRead) : notice,
        )
        .toList();
    return viewState.copyWith(feed: viewState.feed.copyWith(notices: notices));
  }
}
