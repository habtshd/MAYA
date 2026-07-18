import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/student_provider.dart';

class StudentProfileScreen extends ConsumerStatefulWidget {
  final String studentId;
  const StudentProfileScreen({super.key, required this.studentId});

  @override
  ConsumerState<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(studentDetailsProvider(widget.studentId));

    if (state.isLoading && state.details == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (state.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(state.error!, style: const TextStyle(color: Colors.red))),
      );
    }

    final details = state.details;
    if (details == null) return const SizedBox();
    final student = details.student;

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(student.fullName),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Academics'),
              Tab(text: 'Attendance'),
              Tab(text: 'Payments'),
              Tab(text: 'Support'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Overview Tab
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(radius: 30, child: Icon(Icons.person, size: 30)),
                      title: Text(student.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      subtitle: Text('Grade ${student.grade}${student.section} · ${student.status}'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Guardians', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ...student.guardians.map((g) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.family_restroom),
                          title: Text(g.name),
                          subtitle: Text('${g.relation} · ${g.phone}'),
                          trailing: IconButton(icon: const Icon(Icons.message), onPressed: () {}),
                        ),
                      )),
                ],
              ),
            ),
            // Academics Tab
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: details.grades.length,
              itemBuilder: (context, index) {
                final grade = details.grades[index];
                return Card(
                  child: ListTile(
                    title: Text(grade.subject),
                    subtitle: Text('Teacher: ${grade.teacher}'),
                    trailing: Text('${grade.score}% (${grade.letter})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                );
              },
            ),
            // Attendance Tab
            Center(child: Text('Attendance Rate: ${student.attendanceRate}%')),
            // Payments Tab
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: details.payments.length,
              itemBuilder: (context, index) {
                final p = details.payments[index];
                return Card(
                  child: ListTile(
                    title: Text(p.label),
                    subtitle: Text(p.date),
                    trailing: Text('\$${p.amount} (${p.status})'),
                  ),
                );
              },
            ),
            // Support Tab
            Center(child: Text('Support Plan Active: ${student.supportPlan}')),
          ],
        ),
      ),
    );
  }
}
