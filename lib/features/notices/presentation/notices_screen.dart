import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/notice.dart';
import 'notices_notifier.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedIds = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleMarkSingleRead(Notice notice, bool isBangla) async {
    try {
      await ref
          .read(noticesNotifierProvider.notifier)
          .setNoticeReadStatus(notice.id, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBangla
                ? 'পঠিত হিসেবে সংরক্ষণ করা যায়নি'
                : "Couldn't mark as read",
          ),
          action: SnackBarAction(
            label: isBangla ? 'পুনরায়' : 'RETRY',
            onPressed: () => _handleMarkSingleRead(notice, isBangla),
          ),
        ),
      );
    }
  }

  Future<void> _handleSwipeStatusChange(
    Notice notice,
    bool previousIsRead,
    bool isBangla,
  ) async {
    final nextIsRead = !previousIsRead;
    try {
      await ref
          .read(noticesNotifierProvider.notifier)
          .setNoticeReadStatus(notice.id, nextIsRead);

      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBangla
                ? (nextIsRead ? 'পঠিত হিসেবে চিহ্নিত' : 'অপঠিত হিসেবে চিহ্নিত')
                : (nextIsRead ? 'Marked as read' : 'Marked as unread'),
          ),
          action: SnackBarAction(
            label: isBangla ? 'পূর্বাবস্থায়' : 'UNDO',
            onPressed: () {
              ref
                  .read(noticesNotifierProvider.notifier)
                  .setNoticeReadStatus(notice.id, previousIsRead);
            },
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBangla ? 'স্ট্যাটাস আপডেট করা যায়নি' : "Couldn't update status",
          ),
          action: SnackBarAction(
            label: isBangla ? 'পুনরায়' : 'RETRY',
            onPressed: () =>
                _handleSwipeStatusChange(notice, previousIsRead, isBangla),
          ),
        ),
      );
    }
  }

  Future<void> _handleMarkAllRead(bool isBangla) async {
    try {
      await ref.read(noticesNotifierProvider.notifier).markAllAsRead();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBangla ? 'সব নোটিশ পঠিত করা যায়নি' : "Couldn't mark all as read",
          ),
          action: SnackBarAction(
            label: isBangla ? 'পুনরায়' : 'RETRY',
            onPressed: () => _handleMarkAllRead(isBangla),
          ),
        ),
      );
    }
  }

  void _toggleExpandAndRead(Notice notice, bool isBangla) {
    setState(() {
      if (_expandedIds.contains(notice.id)) {
        _expandedIds.remove(notice.id);
      } else {
        _expandedIds.add(notice.id);
      }
    });

    if (!notice.isRead) {
      _handleMarkSingleRead(notice, isBangla);
    }
  }

  String _categoryLabel(String category, bool isBangla) {
    switch (category) {
      case 'all':
        return isBangla ? 'সব' : 'All';
      case 'classes':
        return isBangla ? 'ক্লাস' : 'Classes';
      case 'exams':
        return isBangla ? 'পরীক্ষা' : 'Exams';
      case 'general':
        return isBangla ? 'সাধারণ' : 'General';
      default:
        return category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final noticesAsync = ref.watch(filteredNoticesProvider);
    final selectedFilter = ref.watch(noticeFilterProvider);
    final selectedCategory = ref.watch(noticeCategoryProvider);
    final unreadCount = ref.watch(unreadCountProvider);
    final searchQuery = ref.watch(noticeSearchQueryProvider);
    final isBangla = ref.watch(isBanglaProvider);
    final colorScheme = Theme.of(context).colorScheme;

    const categories = ['all', 'classes', 'exams', 'general'];

    return Scaffold(
      appBar: AppBar(
        title: Text(isBangla ? 'নোটিশ' : 'Notices'),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(isBanglaProvider.notifier).toggleLanguage(),
            child: Text(isBangla ? 'EN' : 'বাংলা'),
          ),
          TextButton(
            onPressed: unreadCount > 0
                ? () => _handleMarkAllRead(isBangla)
                : null,
            child: Text(isBangla ? 'সব পঠিত' : 'Mark all read'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Badge(
                label: Text('$unreadCount'),
                isLabelVisible: unreadCount > 0,
                child: const Icon(Icons.notifications_outlined),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: isBangla ? 'নোটিশ খুঁজুন...' : 'Search notices...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(noticeSearchQueryProvider.notifier)
                              .setQuery('');
                        },
                      ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) {
                ref.read(noticeSearchQueryProvider.notifier).setQuery(value);
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(isBangla ? 'সব' : 'All'),
                  selected: selectedFilter == NoticeFilter.all,
                  onSelected: (_) {
                    ref
                        .read(noticeFilterProvider.notifier)
                        .setFilter(NoticeFilter.all);
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(
                    isBangla ? 'অপঠিত ($unreadCount)' : 'Unread ($unreadCount)',
                  ),
                  selected: selectedFilter == NoticeFilter.unread,
                  onSelected: (_) {
                    ref
                        .read(noticeFilterProvider.notifier)
                        .setFilter(NoticeFilter.unread);
                  },
                ),
                const SizedBox(width: 12),
                ...categories.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(_categoryLabel(category, isBangla)),
                      selected: selectedCategory == category,
                      onSelected: (_) {
                        ref
                            .read(noticeCategoryProvider.notifier)
                            .setCategory(category);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(noticesNotifierProvider.notifier).refreshNotices(),
              child: noticesAsync.when(
                loading: () => const _SkeletonList(),
                error: (err, _) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: 340,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: colorScheme.error.withValues(
                                    alpha: 0.12,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.warning_amber_rounded,
                                  size: 32,
                                  color: colorScheme.error,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                isBangla
                                    ? 'নোটিশ লোড করা যায়নি'
                                    : "Couldn't load notices",
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isBangla
                                    ? 'আপনার ইন্টারনেট সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।'
                                    : 'Check your connection and try again.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  ref
                                      .read(noticesNotifierProvider.notifier)
                                      .refreshNotices();
                                },
                                child: Text(
                                  isBangla ? 'আবার চেষ্টা করুন' : 'Retry',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                data: (notices) {
                  if (notices.isEmpty) {
                    final isUnreadEmpty = selectedFilter == NoticeFilter.unread;
                    final emptyTitle = isUnreadEmpty
                        ? (isBangla
                              ? 'সব নোটিশ পড়া হয়েছে'
                              : "You're all caught up")
                        : (isBangla ? 'কোনো নোটিশ নেই' : 'No notices yet');
                    final emptySubtitle = isUnreadEmpty
                        ? (isBangla
                              ? 'কোনো অপঠিত নোটিশ বাকি নেই।'
                              : 'You have read all your notices.')
                        : (isBangla
                              ? 'আপনার প্রতিষ্ঠানের নতুন নোটিশ এখানে দেখা যাবে।'
                              : 'New notices from your school show up here');

                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: 340,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withValues(
                                        alpha: 0.12,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isUnreadEmpty
                                          ? Icons.mark_email_read_outlined
                                          : Icons.campaign_outlined,
                                      size: 32,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    emptyTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    emptySubtitle,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: notices.length,
                    itemBuilder: (context, index) {
                      final notice = notices[index];
                      final isExpanded = _expandedIds.contains(notice.id);
                      final title = notice.titleFor(isBangla);
                      final body = notice.bodyFor(isBangla);
                      final attachmentLabel = notice.attachmentLabelFor(
                        isBangla,
                      );

                      return Dismissible(
                        key: ValueKey('dismiss_${notice.id}_${notice.isRead}'),
                        direction: DismissDirection.horizontal,
                        confirmDismiss: (_) async {
                          await _handleSwipeStatusChange(
                            notice,
                            notice.isRead,
                            isBangla,
                          );
                          return false;
                        },
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          color: colorScheme.primary.withValues(alpha: 0.15),
                          child: Row(
                            children: [
                              Icon(
                                notice.isRead
                                    ? Icons.mark_email_unread_outlined
                                    : Icons.mark_email_read_outlined,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                notice.isRead
                                    ? (isBangla ? 'অপঠিত করুন' : 'Mark unread')
                                    : (isBangla ? 'পঠিত করুন' : 'Mark read'),
                              ),
                            ],
                          ),
                        ),
                        secondaryBackground: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          color: colorScheme.primary.withValues(alpha: 0.15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                notice.isRead
                                    ? (isBangla ? 'অপঠিত করুন' : 'Mark unread')
                                    : (isBangla ? 'পঠিত করুন' : 'Mark read'),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                notice.isRead
                                    ? Icons.mark_email_unread_outlined
                                    : Icons.mark_email_read_outlined,
                                color: colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                        child: Opacity(
                          opacity: notice.isRead ? 0.85 : 1.0,
                          child: Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () =>
                                  _toggleExpandAndRead(notice, isBangla),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (!notice.isRead)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            margin: const EdgeInsets.only(
                                              right: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: colorScheme.primary,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        Expanded(
                                          child: Text(
                                            title,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: notice.isRead
                                                  ? FontWeight.normal
                                                  : FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        if (!notice.isRead)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  colorScheme.primaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              isBangla ? 'নতুন' : 'New',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: colorScheme
                                                    .onPrimaryContainer,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          isExpanded
                                              ? Icons.expand_less
                                              : Icons.expand_more,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _categoryLabel(notice.category, isBangla),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: colorScheme.primary,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      body,
                                      maxLines: isExpanded ? null : 2,
                                      overflow: isExpanded
                                          ? TextOverflow.visible
                                          : TextOverflow.ellipsis,
                                    ),
                                    if (notice.hasAttachment &&
                                        attachmentLabel != null) ...[
                                      const SizedBox(height: 10),
                                      Chip(
                                        avatar: const Icon(
                                          Icons.attach_file,
                                          size: 16,
                                        ),
                                        label: Text(attachmentLabel),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    final baseColor = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (_, _) => Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 180,
                height: 16,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                height: 12,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 240,
                height: 12,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}