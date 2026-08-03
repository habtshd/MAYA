import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/data/models/calendar_event_model.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/data/repositories/calendar_repository.dart';

enum CalendarViewType { month, week, day, agenda }

class CalendarState {
  final List<CalendarEvent> events;
  final bool isLoading;
  final String? error;
  final DateTime selectedDate;
  final CalendarViewType activeView;
  final String searchQuery;
  final String? categoryFilter;
  final String? conflictWarning;

  CalendarState({
    this.events = const [],
    this.isLoading = false,
    this.error,
    required this.selectedDate,
    this.activeView = CalendarViewType.month,
    this.searchQuery = '',
    this.categoryFilter,
    this.conflictWarning,
  });

  CalendarState copyWith({
    List<CalendarEvent>? events,
    bool? isLoading,
    String? error,
    DateTime? selectedDate,
    CalendarViewType? activeView,
    String? searchQuery,
    String? categoryFilter,
    String? conflictWarning,
  }) {
    return CalendarState(
      events: events ?? this.events,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      selectedDate: selectedDate ?? this.selectedDate,
      activeView: activeView ?? this.activeView,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      conflictWarning: conflictWarning, // Intentionally nullable copy (clear if not provided)
    );
  }
}

class CalendarNotifier extends StateNotifier<CalendarState> {
  final CalendarRepository _repo;

  CalendarNotifier(this._repo) : super(CalendarState(selectedDate: DateTime.now())) {
    loadEvents();
  }

  Future<void> loadEvents() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final events = await _repo.getEvents();
      state = state.copyWith(isLoading: false, events: events);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setView(CalendarViewType view) {
    state = state.copyWith(activeView: view);
  }

  void setSelectedDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setCategoryFilter(String? category) {
    state = state.copyWith(categoryFilter: category);
  }

  Future<bool> createEvent(CalendarEvent event) async {
    final conflict = _detectConflict(event);
    if (conflict != null) {
      state = state.copyWith(conflictWarning: conflict);
      return false; // Creation blocked by conflict
    }

    try {
      final newEvent = await _repo.createEvent(event);
      state = state.copyWith(
        events: [...state.events, newEvent],
        conflictWarning: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> updateEvent(CalendarEvent event) async {
    final conflict = _detectConflict(event, excludeId: event.id);
    if (conflict != null) {
      state = state.copyWith(conflictWarning: conflict);
      return false;
    }

    try {
      final updatedEvent = await _repo.updateEvent(event);
      final index = state.events.indexWhere((e) => e.id == event.id);
      if (index != -1) {
        final newEvents = List<CalendarEvent>.from(state.events)..[index] = updatedEvent;
        state = state.copyWith(events: newEvents, conflictWarning: null);
      }
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> deleteEvent(String id) async {
    try {
      await _repo.deleteEvent(id);
      state = state.copyWith(
        events: state.events.where((e) => e.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  void clearConflictWarning() {
    state = state.copyWith(conflictWarning: null);
  }

  String? _detectConflict(CalendarEvent newEvent, {String? excludeId}) {
    for (final event in state.events) {
      if (excludeId != null && event.id == excludeId) continue;
      
      // Check time overlap
      final overlaps = newEvent.startTime.isBefore(event.endTime) && 
                       newEvent.endTime.isAfter(event.startTime);
      
      if (overlaps) {
        if (newEvent.staffId != null && newEvent.staffId == event.staffId) {
          return 'Staff member is already booked for "${event.title}" during this time.';
        }
        if (newEvent.studentId != null && newEvent.studentId == event.studentId) {
          return 'Student is already scheduled for "${event.title}" during this time.';
        }
        if (newEvent.location.isNotEmpty && newEvent.location == event.location) {
          return 'Location "${event.location}" is already booked for "${event.title}".';
        }
      }
    }
    return null;
  }

  List<CalendarEvent> get filteredEvents {
    return state.events.where((e) {
      if (state.categoryFilter != null && state.categoryFilter != 'All' && e.category != state.categoryFilter) return false;
      if (state.searchQuery.isNotEmpty) {
        final query = state.searchQuery.toLowerCase();
        return e.title.toLowerCase().contains(query) || 
               e.description.toLowerCase().contains(query) ||
               e.location.toLowerCase().contains(query);
      }
      return true;
    }).toList();
  }
}

final calendarProvider = StateNotifierProvider<CalendarNotifier, CalendarState>((ref) {
  return CalendarNotifier(ref.watch(calendarRepositoryProvider));
});
