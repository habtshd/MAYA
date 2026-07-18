import 'package:flutter/material.dart';

class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAllDay;
  final String category; // Therapy Session, Appointment, Meeting, Deadline, Holiday, etc.
  final String location;
  final String status; // Scheduled, In Progress, Completed, Cancelled
  final List<String> participants;
  final String? studentId;
  final String? staffId;
  final Color? color;

  const CalendarEvent({
    required this.id,
    required this.title,
    this.description = '',
    required this.startTime,
    required this.endTime,
    this.isAllDay = false,
    required this.category,
    this.location = '',
    this.status = 'Scheduled',
    this.participants = const [],
    this.studentId,
    this.staffId,
    this.color,
  });

  CalendarEvent copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    bool? isAllDay,
    String? category,
    String? location,
    String? status,
    List<String>? participants,
    String? studentId,
    String? staffId,
    Color? color,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isAllDay: isAllDay ?? this.isAllDay,
      category: category ?? this.category,
      location: location ?? this.location,
      status: status ?? this.status,
      participants: participants ?? this.participants,
      studentId: studentId ?? this.studentId,
      staffId: staffId ?? this.staffId,
      color: color ?? this.color,
    );
  }
}
