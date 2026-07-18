import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/assignment_model.dart';

class AssignmentRepository {
  final List<Assignment> _mockAssignments = [
    Assignment(
      id: 'A001',
      title: 'Algebra Midterm Prep',
      description: 'Complete the review packet for chapters 1-5.',
      subject: 'Mathematics',
      assignedTo: 'Grade 10 - A',
      createdDate: DateTime.now().subtract(const Duration(days: 5)),
      dueDate: DateTime.now().add(const Duration(days: 2)),
      priority: 'High',
      status: 'Assigned',
      totalSubmissionsExpected: 30,
      submissionsReceived: 12,
    ),
    Assignment(
      id: 'A002',
      title: 'History Essay: The Industrial Revolution',
      description: 'Write a 1500-word essay on the impacts of the Industrial Revolution.',
      subject: 'History',
      assignedTo: 'Grade 11',
      createdDate: DateTime.now().subtract(const Duration(days: 10)),
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      priority: 'Medium',
      status: 'Overdue',
      totalSubmissionsExpected: 25,
      submissionsReceived: 20,
    ),
    Assignment(
      id: 'A003',
      title: 'Biology Lab Report',
      description: 'Submit the final report for the cell osmosis experiment.',
      subject: 'Science',
      assignedTo: 'Group B',
      createdDate: DateTime.now().subtract(const Duration(days: 2)),
      dueDate: DateTime.now().add(const Duration(days: 5)),
      priority: 'High',
      status: 'Draft',
      totalSubmissionsExpected: 15,
      submissionsReceived: 0,
    ),
    Assignment(
      id: 'A004',
      title: 'Reading Log: Week 4',
      description: 'Log your reading minutes for the week.',
      subject: 'English',
      assignedTo: 'Grade 9',
      createdDate: DateTime.now().subtract(const Duration(days: 3)),
      dueDate: DateTime.now().add(const Duration(days: 4)),
      priority: 'Low',
      status: 'In Progress',
      totalSubmissionsExpected: 40,
      submissionsReceived: 38,
    ),
  ];

  Future<List<Assignment>> getAssignments({String? statusFilter, String? categoryFilter}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    var results = List<Assignment>.from(_mockAssignments);
    if (statusFilter != null && statusFilter != 'All Statuses') {
      results = results.where((a) => a.status == statusFilter).toList();
    }
    if (categoryFilter != null && categoryFilter != 'All Categories') {
      results = results.where((a) => a.subject == categoryFilter).toList();
    }
    return results;
  }

  Future<AssignmentSummary> getSummary() async {
    await Future.delayed(const Duration(milliseconds: 400));
    int active = _mockAssignments.where((a) => a.status == 'Assigned' || a.status == 'In Progress').length;
    int pending = _mockAssignments.where((a) => a.status == 'Draft').length;
    int overdue = _mockAssignments.where((a) => a.status == 'Overdue').length;
    int submitted = _mockAssignments.where((a) => a.status == 'Submitted').length;
    return AssignmentSummary(
      total: _mockAssignments.length,
      active: active,
      pending: pending,
      submitted: submitted,
      overdue: overdue,
    );
  }

  Future<AssignmentAnalytics> getAnalytics() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return const AssignmentAnalytics(
      completionRate: 85.5,
      avgCompletionDays: 3.2,
      submissionTrends: [
        MonthlyTrend(month: 'Jan', completed: 120, missed: 5),
        MonthlyTrend(month: 'Feb', completed: 135, missed: 8),
        MonthlyTrend(month: 'Mar', completed: 150, missed: 2),
        MonthlyTrend(month: 'Apr', completed: 110, missed: 15),
      ],
    );
  }

  Future<Assignment> createAssignment(Assignment assignment) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _mockAssignments.insert(0, assignment);
    return assignment;
  }
  
  Future<void> updateAssignmentStatus(String id, String newStatus) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _mockAssignments.indexWhere((a) => a.id == id);
    if (index != -1) {
      _mockAssignments[index] = _mockAssignments[index].copyWith(status: newStatus);
    }
  }

  Future<void> deleteAssignment(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockAssignments.removeWhere((a) => a.id == id);
  }
}

final assignmentRepositoryProvider = Provider<AssignmentRepository>((ref) {
  return AssignmentRepository();
});
