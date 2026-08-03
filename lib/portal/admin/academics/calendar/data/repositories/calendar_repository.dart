import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/data/models/calendar_event_model.dart';

class CalendarRepository {
  // Mock data backend
  CalendarRepository() {
    // We will initialize from SharedPreferences in getEvents.
  }

  Future<void> _seedInitialData(SharedPreferences prefs) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final initialEvents = [
      CalendarEvent(
        id: 'evt_1',
        title: 'Speech Therapy - Liam N.',
        description: 'Weekly articulation session',
        startTime: today.add(const Duration(hours: 9)),
        endTime: today.add(const Duration(hours: 10)),
        category: 'Therapy Session',
        location: 'Room 102',
        studentId: 'stu_1',
        staffId: 'stf_1',
        color: Colors.blue,
      ),
      CalendarEvent(
        id: 'evt_2',
        title: 'Staff Meeting',
        description: 'Monthly department alignment',
        startTime: today.add(const Duration(hours: 11)),
        endTime: today.add(const Duration(hours: 12, minutes: 30)),
        category: 'Meeting',
        location: 'Conference Room A',
        participants: ['All Staff'],
        color: Colors.purple,
      ),
      CalendarEvent(
        id: 'evt_3',
        title: 'Parent Review - Sarah T.',
        description: 'Quarterly IEP review',
        startTime: today.add(const Duration(hours: 14)),
        endTime: today.add(const Duration(hours: 15)),
        category: 'Appointment',
        studentId: 'stu_2',
        color: Colors.orange,
      ),
      CalendarEvent(
        id: 'evt_4',
        title: 'Fall Festival',
        description: 'Annual school festival',
        startTime: today.add(const Duration(days: 2)),
        endTime: today.add(const Duration(days: 2)),
        isAllDay: true,
        category: 'School Event',
        color: Colors.teal,
      ),
      CalendarEvent(
        id: 'evt_5',
        title: 'Math Assignment Due',
        startTime: today.subtract(const Duration(days: 1, hours: 15)),
        endTime: today.subtract(const Duration(days: 1, hours: 15)),
        category: 'Deadline',
        color: Colors.red,
      ),
    ];
    await prefs.setString('calendar_events',
        jsonEncode(initialEvents.map((e) => e.toJson()).toList()));
  }

  Future<List<CalendarEvent>> getEvents() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('calendar_events');

    if (raw == null) {
      await _seedInitialData(prefs);
      raw = prefs.getString('calendar_events');
    }

    if (raw != null) {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<CalendarEvent> createEvent(CalendarEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    final events = await getEvents();

    final newEvent =
        event.copyWith(id: 'evt_${DateTime.now().millisecondsSinceEpoch}');
    events.add(newEvent);

    await prefs.setString(
        'calendar_events', jsonEncode(events.map((e) => e.toJson()).toList()));
    return newEvent;
  }

  Future<CalendarEvent> updateEvent(CalendarEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    final events = await getEvents();

    final index = events.indexWhere((e) => e.id == event.id);
    if (index != -1) {
      events[index] = event;
      await prefs.setString('calendar_events',
          jsonEncode(events.map((e) => e.toJson()).toList()));
    }
    return event;
  }

  Future<void> deleteEvent(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final events = await getEvents();

    events.removeWhere((e) => e.id == id);
    await prefs.setString(
        'calendar_events', jsonEncode(events.map((e) => e.toJson()).toList()));
  }
}

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepository();
});
