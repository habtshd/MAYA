import 'package:flutter/material.dart';

class StudentCourseModel {
  final String id;
  final String name;
  final String code;
  final String teacherName;
  final String teacherAvatarUrl; // Can be initials for now
  final double progress; // 0.0 to 1.0
  final String currentGrade;
  final String nextClassTime;
  final String nextClassRoom;
  final Color themeColor;

  StudentCourseModel({
    required this.id,
    required this.name,
    required this.code,
    required this.teacherName,
    required this.teacherAvatarUrl,
    required this.progress,
    required this.currentGrade,
    required this.nextClassTime,
    required this.nextClassRoom,
    required this.themeColor,
  });
}
