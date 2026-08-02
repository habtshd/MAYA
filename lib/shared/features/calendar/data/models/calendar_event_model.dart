import 'package:flutter/material.dart';

class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAllDay;
  final String
      category; // Therapy Session, Appointment, Meeting, Deadline, Holiday, etc.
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

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'])
          : DateTime.now(),
      isAllDay: json['isAllDay'] as bool? ?? false,
      category: json['category'] as String? ?? 'General',
      location: json['location'] as String? ?? '',
      status: json['status'] as String? ?? 'Scheduled',
      participants: (json['participants'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      studentId: json['studentId'] as String?,
      staffId: json['staffId'] as String?,
      color: json['color'] != null ? Color(json['color'] as int) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'isAllDay': isAllDay,
      'category': category,
      'location': location,
      'status': status,
      'participants': participants,
      'studentId': studentId,
      'staffId': staffId,
      'color': color?.toARGB32(),
    };
  }
}
