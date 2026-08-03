import 'package:flutter/material.dart';

enum AssignmentStatus { pending, submitted, graded, overdue }
enum AssignmentType { assignment, homework }

class StudentAssignmentModel {
  final String id;
  final String title;
  final String subject;
  final String dueDate;
  final AssignmentStatus status;
  final AssignmentType type;
  final String? score; // e.g., '95/100' or 'A-'
  final Color themeColor;

  StudentAssignmentModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    required this.status,
    required this.type,
    this.score,
    required this.themeColor,
  });
}
