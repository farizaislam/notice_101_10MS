import 'notice.dart';

abstract interface class NoticesRepository {
  Future<List<Notice>> fetchNotices();
  Future<void> markAsRead(String id, bool isRead);
}
