import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/student/data/models/student_certificate_model.dart';

final studentCertificatesProvider = FutureProvider<List<StudentCertificateModel>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 600));

  return [
    StudentCertificateModel(
      id: 'c1',
      title: 'Python for Beginners',
      issuer: 'Maya Online Learning',
      issueDate: 'August 12, 2026',
      imageUrl: 'assets/images/certificate_badge.png', // Fallback icon in UI
      themeColor: Colors.blue,
    ),
    StudentCertificateModel(
      id: 'c2',
      title: 'Basic First Aid & CPR',
      issuer: 'Red Cross Society',
      issueDate: 'July 05, 2026',
      imageUrl: 'assets/images/certificate_badge.png',
      themeColor: Colors.redAccent,
    ),
    StudentCertificateModel(
      id: 'c3',
      title: 'Science Fair Finalist',
      issuer: 'Maya Science Dept',
      issueDate: 'March 20, 2026',
      imageUrl: 'assets/images/certificate_badge.png',
      themeColor: Colors.purple,
    ),
  ];
});
