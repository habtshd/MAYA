class Announcement {
  final String id;
  final String title;
  final String content;
  final String author;
  final String authorRole;
  final String audience; // Everyone, Teachers, Parents, Students, Specific Group
  final String priority; // Normal, Important, Urgent
  final String status; // Draft, Scheduled, Published, Expired, Archived
  final DateTime? publishedDate;
  final DateTime? scheduledDate;
  final DateTime? expirationDate;
  final int totalRecipients;
  final int readCount;
  final int engagementCount;

  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.authorRole,
    required this.audience,
    required this.priority,
    required this.status,
    this.publishedDate,
    this.scheduledDate,
    this.expirationDate,
    this.totalRecipients = 0,
    this.readCount = 0,
    this.engagementCount = 0,
  });

  double get readPercentage => totalRecipients == 0 ? 0 : (readCount / totalRecipients) * 100;
  double get engagementRate => readCount == 0 ? 0 : (engagementCount / readCount) * 100;

  Announcement copyWith({
    String? id,
    String? title,
    String? content,
    String? author,
    String? authorRole,
    String? audience,
    String? priority,
    String? status,
    DateTime? publishedDate,
    DateTime? scheduledDate,
    DateTime? expirationDate,
    int? totalRecipients,
    int? readCount,
    int? engagementCount,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      author: author ?? this.author,
      authorRole: authorRole ?? this.authorRole,
      audience: audience ?? this.audience,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      publishedDate: publishedDate ?? this.publishedDate,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      expirationDate: expirationDate ?? this.expirationDate,
      totalRecipients: totalRecipients ?? this.totalRecipients,
      readCount: readCount ?? this.readCount,
      engagementCount: engagementCount ?? this.engagementCount,
    );
  }
}

class AnnouncementAnalytics {
  final int totalAnnouncements;
  final int published;
  final int scheduled;
  final int drafts;
  final int archived;
  final List<AnnouncementTrend> publishingTrends;

  const AnnouncementAnalytics({
    required this.totalAnnouncements,
    required this.published,
    required this.scheduled,
    required this.drafts,
    required this.archived,
    required this.publishingTrends,
  });
}

class AnnouncementTrend {
  final String period; // e.g., "Jan", "Feb"
  final int count;
  final double averageReadRate;

  const AnnouncementTrend({
    required this.period,
    required this.count,
    required this.averageReadRate,
  });
}
