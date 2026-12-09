import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/notice.dart';
import 'notices_notifier.dart';

class NoticeDetailScreen extends ConsumerWidget {
  const NoticeDetailScreen({super.key, required this.noticeId});

  final String noticeId;

  Future<void> _markRead(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
    bool isBangla,
  ) async {
    try {
      await ref
          .read(noticesNotifierProvider.notifier)
          .setNoticeReadStatus(notice.id, true);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBangla
                ? 'পঠিত হিসেবে সংরক্ষণ করা যায়নি'
                : "Couldn't mark as read",
          ),
          action: SnackBarAction(
            label: isBangla ? 'পুনরায়' : 'RETRY',
            onPressed: () => _markRead(context, ref, notice, isBangla),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesNotifierProvider);
    final isBangla = ref.watch(isBanglaProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isBangla ? 'নোটিশের বিবরণ' : 'Notice Details'),
      ),
      body: noticesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(isBangla ? 'নোটিশ লোড করা যায়নি' : "Couldn't load notices"),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () =>
                    ref.read(noticesNotifierProvider.notifier).refreshNotices(),
                child: Text(isBangla ? 'আবার চেষ্টা করুন' : 'Retry'),
              ),
            ],
          ),
        ),
        data: (notices) {
          Notice? notice;
          for (final item in notices) {
            if (item.id == noticeId) {
              notice = item;
              break;
            }
          }

          if (notice == null) {
            return Center(
              child: Text(
                isBangla ? 'নোটিশ পাওয়া যায়নি' : 'Notice not found',
              ),
            );
          }

          final currentNotice = notice;
          final attachmentLabel = currentNotice.attachmentLabelFor(isBangla);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(label: Text(currentNotice.category)),
                    const SizedBox(width: 8),
                    if (!currentNotice.isRead)
                      Chip(
                        backgroundColor: colorScheme.primaryContainer,
                        label: Text(
                          isBangla ? 'নতুন' : 'New',
                          style: TextStyle(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  currentNotice.titleFor(isBangla),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  currentNotice.publishedAt.toString(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Divider(height: 24),
                Text(
                  currentNotice.bodyFor(isBangla),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (currentNotice.hasAttachment && attachmentLabel != null) ...[
                  const SizedBox(height: 16),
                  Chip(
                    avatar: const Icon(Icons.attach_file, size: 18),
                    label: Text(attachmentLabel),
                  ),
                ],
                const Spacer(),
                if (!currentNotice.isRead)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          _markRead(context, ref, currentNotice, isBangla),
                      child: Text(
                        isBangla ? 'পঠিত হিসেবে চিহ্নিত করুন' : 'Mark as read',
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
