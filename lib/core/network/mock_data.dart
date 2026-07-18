import 'dart:math';

final List<Map<String, dynamic>> mockStudentsList = List.generate(50, (index) {
  final random = Random(index); // seed to keep it consistent
  final isMale = random.nextBool();
  final firstNamesM = ['Ali', 'Omar', 'Kian', 'James', 'Liam', 'Elias', 'Tariq', 'Noah', 'Zain', 'Luca'];
  final firstNamesF = ['Amara', 'Sophia', 'Layla', 'Mia', 'Aisha', 'Chloe', 'Zoe', 'Fatima', 'Nour', 'Maya'];
  final lastNames = ['Al-Mansoor', 'Tanaka', 'Smith', 'Osei', 'Khan', 'Chen', 'Patel', 'Garcia', 'Müller', 'Kim'];
  
  final fn = isMale ? firstNamesM[random.nextInt(firstNamesM.length)] : firstNamesF[random.nextInt(firstNamesF.length)];
  final ln = lastNames[random.nextInt(lastNames.length)];
  
  final idNum = index + 1;
  final formattedId = 'MY${idNum.toString().padLeft(4, '0')}';
  final grades = ['Early Years', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'];
  final grade = grades[random.nextInt(grades.length)];
  final sections = ['A', 'B', 'C', 'D'];
  
  return {
    "id": formattedId,
    "firstName": fn,
    "lastName": ln,
    "fullName": "$fn $ln",
    "initials": "${fn[0]}${ln[0]}",
    "grade": grade,
    "section": sections[random.nextInt(sections.length)],
    "homeroom": "Room ${100 + random.nextInt(50)}",
    "nationality": ["🇬🇭 Ghana", "🇯🇵 Japan", "🇦🇪 UAE", "🇬🇧 UK", "🇺🇸 USA", "🇮🇳 India", "🇨🇦 Canada"][random.nextInt(7)],
    "languages": ["English", if (random.nextBool()) "Arabic", if (random.nextBool()) "Spanish"],
    "gender": isMale ? "M" : "F",
    "dob": "20${10 + random.nextInt(10)}-0${1 + random.nextInt(9)}-1${random.nextInt(9)}",
    "age": 5 + random.nextInt(13),
    "enrolled": "202${1 + random.nextInt(3)}-09-01",
    "status": random.nextDouble() > 0.1 ? "active" : "inactive",
    "attendanceRate": 80 + random.nextInt(20),
    "gpa": 2.0 + (random.nextDouble() * 2),
    "paymentStatus": random.nextDouble() > 0.2 ? "paid" : "pending",
    "outstanding": random.nextDouble() > 0.8 ? (random.nextInt(5) * 1000).toDouble() : 0.0,
    "supportPlan": random.nextDouble() > 0.8,
    "guardians": [
      {
        "name": "Parent $ln",
        "relation": "Parent",
        "email": "parent.$ln@example.com",
        "phone": "+971 50 123 45$index",
        "isEmergencyContact": true
      }
    ],
    "email": "$fn.$ln@maya-school.org".toLowerCase(),
    "address": "${random.nextInt(100)} Palm Grove, Dubai"
  };
});

Map<String, dynamic> generateMockStudentDetails(String id) {
  final baseStudent = mockStudentsList.firstWhere(
    (s) => s['id'] == id, 
    orElse: () => mockStudentsList[0]
  );

  return {
    "student": baseStudent,
    "grades": [
      {"subject": "Mathematics", "score": 85, "letter": "B", "teacher": "Rivera"},
      {"subject": "Science", "score": 92, "letter": "A", "teacher": "Chen"},
      {"subject": "English Language", "score": 78, "letter": "C", "teacher": "Thorne"},
      {"subject": "History", "score": 88, "letter": "B+", "teacher": "Vance"},
      {"subject": "Physical Education", "score": 95, "letter": "A+", "teacher": "Smith"},
    ],
    "payments": [
      {"label": "Term 1 tuition", "amount": 3200.0, "status": "paid", "date": "2025-09-05"},
      {"label": "Term 2 tuition", "amount": 3200.0, "status": baseStudent["paymentStatus"], "date": "2026-01-15"}
    ],
    "attendanceRecords": [
      {"date": "2026-07-15", "status": "present"},
      {"date": "2026-07-16", "status": "absent", "reason": "Medical"},
      {"date": "2026-07-17", "status": "late", "reason": "Traffic"},
    ],
    "behaviorIncidents": [
      {"date": "2026-06-10", "type": "positive", "description": "Helped a classmate with science project.", "reportedBy": "Mr. Chen"},
      {"date": "2026-05-22", "type": "concern", "description": "Disruptive during reading time.", "reportedBy": "Ms. Thorne"},
    ],
    "supportPlans": baseStudent['supportPlan'] == true ? [
      {
        "id": "SP-101",
        "type": "Learning Support",
        "status": "active",
        "reviewDate": "2026-08-15",
        "goals": ["Improve reading comprehension", "Focus on phonics"],
        "accommodations": ["Extra time on tests", "Seating near front"]
      }
    ] : [],
    "medicalAlerts": [
      {"condition": "Peanut Allergy", "severity": "high", "instructions": "EpiPen in nurse office. Avoid all nuts."},
      {"condition": "Asthma", "severity": "medium", "instructions": "Inhaler kept in student backpack."}
    ],
    "sessions": baseStudent['supportPlan'] == true ? [
      {"date": "2026-07-10", "specialist": "Dr. Sarah", "type": "Speech Therapy", "notes": "Good progress on articulation."},
      {"date": "2026-07-17", "specialist": "Dr. Sarah", "type": "Speech Therapy", "notes": "Struggled slightly with R sounds."}
    ] : [],
    "documents": [
      {"id": "d1", "name": "Passport Copy.pdf", "category": "Enrollment", "uploadDate": "2023-08-01", "expirationDate": "2027-08-01", "url": "#"},
      {"id": "d2", "name": "Medical Clearance.pdf", "category": "Medical", "uploadDate": "2025-09-01", "url": "#"},
    ],
    "timeline": [
      {"date": "2021-09-01", "title": "Enrolled", "description": "Student officially enrolled at Maya.", "category": "admin"},
      {"date": "2023-06-15", "title": "Promoted", "description": "Promoted to next grade level.", "category": "academic"},
      {"date": "2025-11-20", "title": "Parent Meeting", "description": "Term 1 review meeting completed.", "category": "support"}
    ],
    "communications": [
      {"date": "2026-07-01", "sender": "School Admin", "recipient": "Parent", "subject": "Term 2 Welcome", "snippet": "Welcome to term 2. Please find attached..."},
      {"date": "2026-06-15", "sender": "Mr. Rivera", "recipient": "Parent", "subject": "Math Progress", "snippet": "I wanted to share an update on mathematics progress..."}
    ],
    "reports": [
      {"id": "r1", "title": "Term 1 Progress Report", "date": "2025-12-15", "type": "academic", "url": "#"},
      {"id": "r2", "title": "Term 2 Progress Report", "date": "2026-04-15", "type": "academic", "url": "#"}
    ]
  };
}

final List<Map<String, dynamic>> mockTeachersList = List.generate(50, (index) {
  final random = Random(index);
  final isMale = random.nextBool();
  final firstNamesM = ['David', 'Michael', 'James', 'Robert', 'John', 'William', 'Richard', 'Thomas', 'Charles', 'Daniel'];
  final firstNamesF = ['Sarah', 'Emma', 'Olivia', 'Ava', 'Isabella', 'Sophia', 'Mia', 'Charlotte', 'Amelia', 'Harper'];
  final lastNames = ['Smith', 'Johnson', 'Williams', 'Jones', 'Brown', 'Davis', 'Miller', 'Wilson', 'Moore', 'Taylor'];
  
  final fn = isMale ? firstNamesM[random.nextInt(firstNamesM.length)] : firstNamesF[random.nextInt(firstNamesF.length)];
  final ln = lastNames[random.nextInt(lastNames.length)];
  
  final idNum = index + 1;
  final formattedId = 'MIS-T-${idNum.toString().padLeft(3, '0')}';
  final departments = ['Mathematics', 'Science', 'English', 'History', 'Physical Education', 'Arts', 'Languages'];
  final dept = departments[random.nextInt(departments.length)];
  
  return {
    "id": formattedId,
    "firstName": fn,
    "lastName": ln,
    "fullName": "$fn $ln",
    "initials": "${fn[0]}${ln[0]}",
    "avatarUrl": "",
    "email": "$fn.$ln@maya-school.org".toLowerCase(),
    "phone": "+971 50 987 65$index",
    "jobTitle": "Senior Teacher",
    "department": dept,
    "employmentStatus": random.nextDouble() > 0.2 ? "Full-time" : "Part-time",
    "availability": random.nextDouble() > 0.1 ? "Available" : "On Leave",
    "status": random.nextDouble() > 0.1 ? "active" : "inactive",
    "dateJoined": "20${15 + random.nextInt(10)}-0${1 + random.nextInt(9)}-1${random.nextInt(9)}",
    "workLocation": "Main Campus",
    "subjectsTaught": [dept],
    "gradeLevels": ["Grade ${5 + random.nextInt(5)}", "Grade ${5 + random.nextInt(5)}"],
    "teachingLoadHours": 15 + random.nextInt(10),
    "assignedClassesCount": 3 + random.nextInt(4),
  };
});

List<Map<String, dynamic>> generateTeachers(int count) {
  return mockTeachersList.take(count).toList();
}

Map<String, dynamic> generateTeacherDetails(String id) {
  final baseTeacher = mockTeachersList.firstWhere(
    (t) => t['id'] == id, 
    orElse: () => mockTeachersList[0]
  );

  return {
    "teacher": baseTeacher,
    "assignments": [
      {"subject": baseTeacher["department"], "grade": "Grade 5", "className": "5A", "studentCount": 24, "academicYear": "2026-2027"},
      {"subject": baseTeacher["department"], "grade": "Grade 6", "className": "6B", "studentCount": 22, "academicYear": "2026-2027"},
    ],
    "schedule": [
      {"day": "Monday", "time": "08:00 AM", "className": "5A", "subject": baseTeacher["department"], "room": "Room 101", "type": "upcoming"},
      {"day": "Monday", "time": "10:00 AM", "className": "6B", "subject": baseTeacher["department"], "room": "Room 102", "type": "upcoming"},
    ],
    "performance": {
      "lessonPlanCompletion": 95,
      "reportSubmission": 90,
      "attendanceRate": 98,
      "lastEvaluationDate": "2026-05-10",
      "evaluationSummary": "Excellent classroom management and student engagement."
    },
    "professionalDevelopment": [
      {"title": "Child Safeguarding Training", "date": "2026-01-15", "status": "completed"},
      {"title": "Advanced Pedagogy", "date": "2026-08-20", "status": "upcoming"},
    ],
    "leaveRecords": [
      {"type": "Sick Leave", "startDate": "2026-03-10", "endDate": "2026-03-12", "status": "completed", "reason": "Flu"},
    ],
    "documents": [
      {"id": "doc1", "name": "Teaching License.pdf", "type": "License", "uploadDate": "2020-08-15", "expirationDate": "2030-08-15", "status": "verified"},
    ],
    "timeline": [
      {"date": "2020-08-15", "title": "Joined Maya International School", "description": "Hired as a Full-time teacher."},
    ],
    "communications": [
      {"id": "c1", "date": "2026-07-10", "sender": "HR Dept", "subject": "Policy Update", "snippet": "Please review the updated leave policy...", "isRead": true},
    ]
  };
}
