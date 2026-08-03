import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/announcements/data/models/announcement_model.dart';
import 'package:maya_flutter/portal/admin/home/announcements/data/repositories/announcements_repository.dart';

class AnnouncementsState {
  final List<Announcement> announcements;
  final AnnouncementAnalytics? analytics;
  final bool isLoading;
  final String searchQuery;
  final String statusFilter; // All, Published, Scheduled, Draft, Archived
  final String error;

  AnnouncementsState({
    this.announcements = const [],
    this.analytics,
    this.isLoading = false,
    this.searchQuery = '',
    this.statusFilter = 'All',
    this.error = '',
  });

  AnnouncementsState copyWith({
    List<Announcement>? announcements,
    AnnouncementAnalytics? analytics,
    bool? isLoading,
    String? searchQuery,
    String? statusFilter,
    String? error,
  }) {
    return AnnouncementsState(
      announcements: announcements ?? this.announcements,
      analytics: analytics ?? this.analytics,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      error: error ?? this.error,
    );
  }
}

class AnnouncementsNotifier extends StateNotifier<AnnouncementsState> {
  final AnnouncementsRepository _repo;

  AnnouncementsNotifier(this._repo) : super(AnnouncementsState()) {
    loadData();
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, error: '');
    try {
      final results = await Future.wait([
        _repo.getAnnouncements(),
        _repo.getAnalytics(),
      ]);
      state = state.copyWith(
        announcements: results[0] as List<Announcement>,
        analytics: results[1] as AnnouncementAnalytics,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatusFilter(String status) {
    state = state.copyWith(statusFilter: status);
  }

  List<Announcement> get filteredAnnouncements {
    var filtered = state.announcements;
    
    if (state.statusFilter != 'All') {
      filtered = filtered.where((a) => a.status == state.statusFilter).toList();
    }
    
    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      filtered = filtered.where((a) => 
        a.title.toLowerCase().contains(query) || 
        a.author.toLowerCase().contains(query)
      ).toList();
    }
    
    return filtered;
  }

  Future<void> createAnnouncement(Announcement announcement) async {
    // Optimistic UI update
    state = state.copyWith(announcements: [announcement, ...state.announcements]);
    try {
      await _repo.createAnnouncement(announcement);
      // Reload analytics implicitly in real app, here we just refresh everything
      loadData();
    } catch (e) {
      state = state.copyWith(error: e.toString());
      loadData(); // revert
    }
  }

  Future<void> archiveAnnouncement(String id) async {
    final original = List<Announcement>.from(state.announcements);
    final index = state.announcements.indexWhere((a) => a.id == id);
    
    if (index != -1) {
      final updated = List<Announcement>.from(state.announcements);
      updated[index] = updated[index].copyWith(status: 'Archived');
      state = state.copyWith(announcements: updated);
      
      try {
        await _repo.updateAnnouncementStatus(id, 'Archived');
        loadData();
      } catch (e) {
        state = state.copyWith(announcements: original, error: e.toString());
      }
    }
  }
  
  Future<void> deleteAnnouncement(String id) async {
    final original = List<Announcement>.from(state.announcements);
    state = state.copyWith(announcements: state.announcements.where((a) => a.id != id).toList());
    try {
      await _repo.deleteAnnouncement(id);
      loadData();
    } catch (e) {
      state = state.copyWith(announcements: original, error: e.toString());
    }
  }
}

final announcementsProvider = StateNotifierProvider<AnnouncementsNotifier, AnnouncementsState>((ref) {
  return AnnouncementsNotifier(ref.watch(announcementsRepositoryProvider));
});
