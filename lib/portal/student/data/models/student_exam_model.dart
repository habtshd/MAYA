import 'package:flutter/material.dart';

enum ExamStatus { upcoming, completed }

class StudentExamModel {
  final String id;
  final String subject;
  final String examTitle;
  final DateTime dateTime;
  final int durationMinutes;
  final String room;
  final ExamStatus status;
  final Color themeColor;

  StudentExamModel({
    required this.id,
    required this.subject,
    required this.examTitle,
    required this.dateTime,
    required this.durationMinutes,
    required this.room,
    required this.status,
    required this.themeColor,
  });
}
