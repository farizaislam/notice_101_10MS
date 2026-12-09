class Notice {
  const Notice({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
    this.attachmentLabelEn,
    this.attachmentLabelBn,
    this.attachmentUrl,
  });

  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final DateTime publishedAt;
  final bool isRead;
  final String? attachmentLabelEn;
  final String? attachmentLabelBn;
  final String? attachmentUrl;

  String titleFor(bool isBangla) => isBangla ? titleBn : titleEn;
  String bodyFor(bool isBangla) => isBangla ? bodyBn : bodyEn;
  String? attachmentLabelFor(bool isBangla) => isBangla
      ? (attachmentLabelBn ?? attachmentLabelEn)
      : (attachmentLabelEn ?? attachmentLabelBn);

  bool get hasAttachment =>
      attachmentUrl != null && attachmentUrl!.trim().isNotEmpty;

  Notice copyWith({
    String? id,
    String? category,
    String? titleEn,
    String? titleBn,
    String? bodyEn,
    String? bodyBn,
    DateTime? publishedAt,
    bool? isRead,
    String? attachmentLabelEn,
    String? attachmentLabelBn,
    String? attachmentUrl,
  }) {
    return Notice(
      id: id ?? this.id,
      category: category ?? this.category,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      bodyEn: bodyEn ?? this.bodyEn,
      bodyBn: bodyBn ?? this.bodyBn,
      publishedAt: publishedAt ?? this.publishedAt,
      isRead: isRead ?? this.isRead,
      attachmentLabelEn: attachmentLabelEn ?? this.attachmentLabelEn,
      attachmentLabelBn: attachmentLabelBn ?? this.attachmentLabelBn,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
    );
  }
}
