import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/notices_repository_impl.dart';
import '../domain/notice.dart';
import '../domain/notices_repository.dart';

enum NoticeFilter { all, unread }

final noticesRepositoryProvider = Provider<NoticesRepository>((ref) {
  return NoticesRepositoryImpl();
});

class LocaleLanguageNotifier extends Notifier<bool> {
  @override
  bool build() => false; // false = English, true = Bangla

  void toggleLanguage() => state = !state;
  void setBangla(bool value) => state = value;
}

final isBanglaProvider = NotifierProvider<LocaleLanguageNotifier, bool>(
  LocaleLanguageNotifier.new,
);

class NoticeFilterNotifier extends Notifier<NoticeFilter> {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void setFilter(NoticeFilter filter) => state = filter;
}

final noticeFilterProvider =
    NotifierProvider<NoticeFilterNotifier, NoticeFilter>(
      NoticeFilterNotifier.new,
    );

class NoticeCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'all';

  void setCategory(String category) => state = category;
}

final noticeCategoryProvider = NotifierProvider<NoticeCategoryNotifier, String>(
  NoticeCategoryNotifier.new,
);

class NoticeSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final noticeSearchQueryProvider =
    NotifierProvider<NoticeSearchQueryNotifier, String>(
      NoticeSearchQueryNotifier.new,
    );

final unreadCountProvider = Provider<int>((ref) {
  final notices = ref.watch(noticesNotifierProvider).value ?? const <Notice>[];
  return notices.where((notice) => !notice.isRead).length;
});

final filteredNoticesProvider = Provider<AsyncValue<List<Notice>>>((ref) {
  final filter = ref.watch(noticeFilterProvider);
  final category = ref.watch(noticeCategoryProvider);
  final query = ref.watch(noticeSearchQueryProvider).trim().toLowerCase();
  final isBangla = ref.watch(isBanglaProvider);
  final noticesAsync = ref.watch(noticesNotifierProvider);

  return noticesAsync.whenData((notices) {
    return notices.where((notice) {
      final matchesFilter = filter == NoticeFilter.all || !notice.isRead;
      if (!matchesFilter) return false;

      final matchesCategory = category == 'all' || notice.category == category;
      if (!matchesCategory) return false;

      if (query.isEmpty) return true;
      final title = notice.titleFor(isBangla).toLowerCase();
      final body = notice.bodyFor(isBangla).toLowerCase();
      return title.contains(query) ||
          body.contains(query) ||
          notice.titleEn.toLowerCase().contains(query) ||
          notice.titleBn.toLowerCase().contains(query) ||
          notice.bodyEn.toLowerCase().contains(query) ||
          notice.bodyBn.toLowerCase().contains(query);
    }).toList();
  });
});

final noticesNotifierProvider =
    AsyncNotifierProvider<NoticesNotifier, List<Notice>>(NoticesNotifier.new);

class NoticesNotifier extends AsyncNotifier<List<Notice>> {
  final Set<String> _inFlightIds = <String>{};
  bool _isMarkingAllRead = false;

  @override
  Future<List<Notice>> build() async {
    final repo = ref.read(noticesRepositoryProvider);
    return repo.fetchNotices();
  }

  void armNextFailure() {
    final repo = ref.read(noticesRepositoryProvider);
    if (repo is NoticesRepositoryImpl) {
      repo.failNextOperation = true;
    }
  }

  Future<void> refreshNotices() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(noticesRepositoryProvider).fetchNotices(),
    );
  }

  Future<void> markNoticeAsRead(String id) async {
    await setNoticeReadStatus(id, true);
  }

  Future<void> setNoticeReadStatus(String id, bool targetIsRead) async {
    if (_inFlightIds.contains(id)) return;

    final currentList = state.value;
    if (currentList == null) return;

    Notice? targetNotice;
    for (final notice in currentList) {
      if (notice.id == id) {
        targetNotice = notice;
        break;
      }
    }

    if (targetNotice == null || targetNotice.isRead == targetIsRead) return;

    _inFlightIds.add(id);
    final previousList = List<Notice>.from(currentList);
    final updatedList = [
      for (final notice in currentList)
        if (notice.id == id) notice.copyWith(isRead: targetIsRead) else notice,
    ];

    state = AsyncData(updatedList);

    try {
      await ref.read(noticesRepositoryProvider).markAsRead(id, targetIsRead);
    } catch (_) {
      state = AsyncData(previousList);
      rethrow;
    } finally {
      _inFlightIds.remove(id);
    }
  }

  Future<void> markAllAsRead() async {
    if (_isMarkingAllRead) return;

    final currentList = state.value;
    if (currentList == null) return;

    final hasUnread = currentList.any((notice) => !notice.isRead);
    if (!hasUnread) return;

    _isMarkingAllRead = true;
    final previousList = List<Notice>.from(currentList);
    final updatedList = [
      for (final notice in currentList)
        notice.isRead ? notice : notice.copyWith(isRead: true),
    ];

    state = AsyncData(updatedList);

    try {
      final repo = ref.read(noticesRepositoryProvider);
      for (final notice in currentList) {
        if (!notice.isRead) {
          await repo.markAsRead(notice.id, true);
        }
      }
    } catch (_) {
      state = AsyncData(previousList);
      rethrow;
    } finally {
      _isMarkingAllRead = false;
    }
  }
}
