import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/announcements/data/models/announcement_model.dart';

class AnnouncementsRepository {
  final List<Announcement> _mockAnnouncements = [
    Announcement(
      id: 'A-001',
      title: 'School Closure due to Severe Weather',
      content:
          'Please be advised that the school will be closed tomorrow due to the expected snowstorm. All classes and extracurricular activities are canceled.',
      author: 'Admin User',
      authorRole: 'Super Admin',
      audience: 'Everyone',
      priority: 'Urgent',
      status: 'Published',
      publishedDate: DateTime.now().subtract(const Duration(hours: 2)),
      totalRecipients: 1500,
      readCount: 1250,
      engagementCount: 300,
    ),
    Announcement(
      id: 'A-002',
      title: 'New Syllabus Uploaded for Grade 10',
      content:
          'The new syllabus for the upcoming semester has been uploaded. Teachers, please review the document in the shared drive.',
      author: 'Curriculum Head',
      authorRole: 'Admin',
      audience: 'Teachers',
      priority: 'Important',
      status: 'Published',
      publishedDate: DateTime.now().subtract(const Duration(days: 1)),
      totalRecipients: 50,
      readCount: 45,
      engagementCount: 12,
    ),
    Announcement(
      id: 'A-003',
      title: 'Annual Science Fair Registration',
      content:
          'Registration for the Annual Science Fair is now open! Please encourage your students to sign up before the deadline next Friday.',
      author: 'Science Dept',
      authorRole: 'Teacher',
      audience: 'Students',
      priority: 'Normal',
      status: 'Scheduled',
      scheduledDate: DateTime.now().add(const Duration(days: 2)),
      totalRecipients: 400,
      readCount: 0,
      engagementCount: 0,
    ),
    const Announcement(
      id: 'A-004',
      title: 'Draft: End of Year Party',
      content: 'Details for the end of year party...',
      author: 'Events Team',
      authorRole: 'Admin',
      audience: 'Everyone',
      priority: 'Normal',
      status: 'Draft',
    ),
  ];

  Future<List<Announcement>> getAnnouncements() async {
    await Future.delayed(const Duration(milliseconds: 600)); // Simulate latency
    return List.from(_mockAnnouncements);
  }

  Future<AnnouncementAnalytics> getAnalytics() async {
    await Future.delayed(const Duration(milliseconds: 300));

    int published =
        _mockAnnouncements.where((a) => a.status == 'Published').length;
    int scheduled =
        _mockAnnouncements.where((a) => a.status == 'Scheduled').length;
    int drafts = _mockAnnouncements.where((a) => a.status == 'Draft').length;
    int archived =
        _mockAnnouncements.where((a) => a.status == 'Archived').length;

    return AnnouncementAnalytics(
      totalAnnouncements: _mockAnnouncements.length,
      published: published,
      scheduled: scheduled,
      drafts: drafts,
      archived: archived,
      publishingTrends: const [
        AnnouncementTrend(period: 'Jan', count: 5, averageReadRate: 80.5),
        AnnouncementTrend(period: 'Feb', count: 8, averageReadRate: 85.0),
        AnnouncementTrend(period: 'Mar', count: 3, averageReadRate: 75.2),
        AnnouncementTrend(period: 'Apr', count: 12, averageReadRate: 92.0),
        AnnouncementTrend(period: 'May', count: 7, averageReadRate: 88.5),
        AnnouncementTrend(period: 'Jun', count: 15, averageReadRate: 95.0),
      ],
    );
  }

  Future<void> createAnnouncement(Announcement announcement) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _mockAnnouncements.insert(0, announcement);
  }

  Future<void> updateAnnouncementStatus(String id, String status) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockAnnouncements.indexWhere((a) => a.id == id);
    if (index != -1) {
      _mockAnnouncements[index] =
          _mockAnnouncements[index].copyWith(status: status);
    }
  }

  Future<void> deleteAnnouncement(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockAnnouncements.removeWhere((a) => a.id == id);
  }
}

final announcementsRepositoryProvider =
    Provider<AnnouncementsRepository>((ref) {
  return AnnouncementsRepository();
});
