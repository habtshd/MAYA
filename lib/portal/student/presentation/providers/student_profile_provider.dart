import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/student/data/models/student_profile_model.dart';

final studentProfileProvider = FutureProvider<StudentProfileModel>((ref) async {
  await Future.delayed(const Duration(milliseconds: 600));

  return StudentProfileModel(
    id: '1',
    studentId: 'ST-2026-042',
    firstName: 'Alex',
    lastName: 'Johnson',
    email: 'alex.johnson@student.maya.edu',
    phone: '+1 (555) 123-4567',
    grade: 'Grade 11',
    section: 'Science Section A',
    bloodGroup: 'O+',
    dateOfBirth: '14 May 2010',
    address: '123 Education Lane, Learning City, ST 12345',
    avatarUrl: 'https://i.pravatar.cc/150?img=11',
    emergencyContactName: 'Sarah Johnson (Mother)',
    emergencyContactPhone: '+1 (555) 987-6543',
  );
});
