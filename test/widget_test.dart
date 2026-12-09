import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/notices_notifier.dart';

class _FakeNoticesRepository implements NoticesRepository {
  _FakeNoticesRepository({this.shouldFailOnMark = false});

  final bool shouldFailOnMark;
  final List<Notice> _items = [
    Notice(
      id: 'n_001',
      category: 'classes',
      titleEn: 'Class rescheduled',
      titleBn: 'ক্লাসের সময় পরিবর্তন',
      bodyEn: "Tomorrow's Math class moves from 4 PM to 5 PM.",
      bodyBn: 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      publishedAt: DateTime(2026, 12, 9),
      isRead: false,
    ),
    Notice(
      id: 'n_002',
      category: 'general',
      titleEn: 'Holiday notice',
      titleBn: 'ছুটির বিজ্ঞপ্তি',
      bodyEn: 'Classes will be off on Monday for the national holiday.',
      bodyBn: 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।',
      publishedAt: DateTime(2026, 12, 8),
      isRead: true,
    ),
  ];

  @override
  Future<List<Notice>> fetchNotices() async {
    return _items.map((n) => n.copyWith()).toList();
  }

  @override
  Future<void> markAsRead(String id, bool isRead) async {
    if (shouldFailOnMark) {
      throw Exception('Failed to update notice');
    }
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].id == id) {
        _items[i] = _items[i].copyWith(isRead: isRead);
        break;
      }
    }
  }
}

void main() {
  test(
    'markNoticeAsRead marks unread notice as read and updates unread count',
    () async {
      final container = ProviderContainer(
        overrides: [
          noticesRepositoryProvider.overrideWithValue(_FakeNoticesRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(noticesNotifierProvider.future);
      expect(container.read(unreadCountProvider), 1);

      await container
          .read(noticesNotifierProvider.notifier)
          .markNoticeAsRead('n_001');

      final notices = container.read(noticesNotifierProvider).value!;
      expect(notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
      expect(container.read(unreadCountProvider), 0);
    },
  );

  test('markNoticeAsRead rolls back state when repository throws', () async {
    final container = ProviderContainer(
      overrides: [
        noticesRepositoryProvider.overrideWithValue(
          _FakeNoticesRepository(shouldFailOnMark: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(noticesNotifierProvider.future);

    await expectLater(
      container
          .read(noticesNotifierProvider.notifier)
          .markNoticeAsRead('n_001'),
      throwsException,
    );

    final notices = container.read(noticesNotifierProvider).value!;
    expect(notices.firstWhere((n) => n.id == 'n_001').isRead, isFalse);
    expect(container.read(unreadCountProvider), 1);
  });

  test('filteredNoticesProvider filters by unread and search query', () async {
    final container = ProviderContainer(
      overrides: [
        noticesRepositoryProvider.overrideWithValue(_FakeNoticesRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(noticesNotifierProvider.future);

    container
        .read(noticeFilterProvider.notifier)
        .setFilter(NoticeFilter.unread);
    final unreadOnly = container.read(filteredNoticesProvider).value!;
    expect(unreadOnly.length, 1);
    expect(unreadOnly.first.id, 'n_001');

    container.read(noticeSearchQueryProvider.notifier).setQuery('Holiday');
    final filteredByQuery = container.read(filteredNoticesProvider).value!;
    expect(filteredByQuery, isEmpty);
  });
}
