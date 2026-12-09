import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notice.dart';
import '../domain/notices_repository.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl({
    this.failNextOperation = false,
    this.artificialDelay = const Duration(milliseconds: 600),
  });

  static const String _readIdsStorageKey = 'read_notice_ids_v1';
  bool failNextOperation;
  final Duration artificialDelay;

  final List<Notice> _seedNotices = [
    Notice(
      id: 'n_001',
      category: 'classes',
      titleEn: 'Class rescheduled',
      titleBn: 'ক্লাসের সময় পরিবর্তন',
      bodyEn: "Tomorrow's Math class moves from 4 PM to 5 PM. Please check the updated room schedule before joining.",
      bodyBn: 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে। যোগ দেওয়ার আগে আপডেট করা সময়সূচি দেখে নিন।',
      publishedAt: DateTime(2026, 12, 9, 9, 45),
      isRead: false,
      attachmentLabelEn: 'Updated Routine PDF',
      attachmentLabelBn: 'আপডেট রুটিন PDF',
      attachmentUrl: 'https://example.com/notices/math-routine.pdf',
    ),
    Notice(
      id: 'n_002',
      category: 'general',
      titleEn: 'Holiday notice',
      titleBn: 'ছুটির বিজ্ঞপ্তি',
      bodyEn: 'Classes will be off on Monday for the national holiday. Regular schedule resumes on Tuesday.',
      bodyBn: 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে। মঙ্গলবার থেকে নিয়মিত ক্লাস চলবে।',
      publishedAt: DateTime(2026, 12, 9, 11, 59, 59),
      isRead: true,
    ),
    Notice(
      id: 'n_003',
      category: 'exams',
      titleEn: 'Exam reminder',
      titleBn: 'পরীক্ষার অনুস্মারক',
      bodyEn: 'Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early with your ID card and stationery.',
      bodyBn: 'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন এবং প্রয়োজনীয় কাগজপত্র সাথে রাখুন।',
      publishedAt: DateTime(2026, 12, 9, 16, 0, 1),
      isRead: false,
      attachmentLabelEn: 'Exam Instructions',
      attachmentLabelBn: 'পরীক্ষার নির্দেশনা',
      attachmentUrl: 'https://example.com/notices/model-test-2.pdf',
    ),
    Notice(
      id: 'n_004',
      category: 'general',
      titleEn: 'App update available',
      titleBn: 'অ্যাপের নতুন সংস্করণ এসেছে',
      bodyEn: 'Update the app to get the latest fixes, offline read sync, and performance improvements.',
      bodyBn: 'সর্বশেষ ফিক্স, অফলাইন রিড সিঙ্ক এবং উন্নত পারফরম্যান্স পেতে অ্যাপ আপডেট করুন।',
      publishedAt: DateTime(2026, 12, 9, 17, 30),
      isRead: true,
    ),
    Notice(
      id: 'n_005',
      category: 'classes',
      titleEn: 'Live class recording available',
      titleBn: 'লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে',
      bodyEn: "Yesterday's English class recording is now available for review and note-taking.",
      bodyBn: 'গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে। রিভিশনের জন্য দেখে নিতে পারেন।',
      publishedAt: DateTime(2026, 12, 9, 19, 0),
      isRead: true,
      attachmentLabelEn: 'Lecture Notes',
      attachmentLabelBn: 'লেকচার নোট',
      attachmentUrl: 'https://example.com/notices/english-notes.pdf',
    ),
  ];

  bool _consumeFailureIfArmed() {
    if (failNextOperation) {
      failNextOperation = false;
      return true;
    }
    return false;
  }

  Future<Set<String>> _loadSavedReadIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_readIdsStorageKey) ?? const <String>[])
        .toSet();
  }

  Future<void> _saveReadIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_readIdsStorageKey, ids.toList());
  }

  @override
  Future<List<Notice>> fetchNotices() async {
    await Future<void>.delayed(artificialDelay);
    if (_consumeFailureIfArmed()) {
      throw Exception('Failed to load notices from server.');
    }

    final savedReadIds = await _loadSavedReadIds();
    for (var i = 0; i < _seedNotices.length; i++) {
      final notice = _seedNotices[i];
      if (savedReadIds.contains(notice.id) && !notice.isRead) {
        _seedNotices[i] = notice.copyWith(isRead: true);
      }
    }

    return _seedNotices.map((n) => n.copyWith()).toList();
  }

  @override
  Future<void> markAsRead(String id, bool isRead) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (_consumeFailureIfArmed()) {
      throw Exception('Could not sync read state with server.');
    }

    for (var i = 0; i < _seedNotices.length; i++) {
      if (_seedNotices[i].id == id) {
        _seedNotices[i] = _seedNotices[i].copyWith(isRead: isRead);
        break;
      }
    }

    final savedIds = await _loadSavedReadIds();
    if (isRead) {
      savedIds.add(id);
    } else {
      savedIds.remove(id);
    }
    await _saveReadIds(savedIds);
  }
}
