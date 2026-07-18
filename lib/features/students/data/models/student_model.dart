class Guardian {
  final String name;
  final String relation;
  final String email;
  final String phone;

  Guardian({required this.name, required this.relation, required this.email, required this.phone});

  factory Guardian.fromJson(Map<String, dynamic> json) {
    return Guardian(
      name: json['name'] as String,
      relation: json['relation'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
    );
  }
}

class GradeEntry {
  final String subject;
  final int score;
  final String letter;
  final String teacher;

  GradeEntry({required this.subject, required this.score, required this.letter, required this.teacher});

  factory GradeEntry.fromJson(Map<String, dynamic> json) {
    return GradeEntry(
      subject: json['subject'] as String,
      score: json['score'] as int,
      letter: json['letter'] as String,
      teacher: json['teacher'] as String,
    );
  }
}

class PaymentEntry {
  final String label;
  final double amount;
  final String status;
  final String date;

  PaymentEntry({required this.label, required this.amount, required this.status, required this.date});

  factory PaymentEntry.fromJson(Map<String, dynamic> json) {
    return PaymentEntry(
      label: json['label'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      date: json['date'] as String,
    );
  }
}

class Student {
  final String id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String initials;
  final String grade;
  final String section;
  final String homeroom;
  final String nationality;
  final List<String> languages;
  final String gender;
  final String dob;
  final int age;
  final String enrolled;
  final String status;
  final int attendanceRate;
  final double gpa;
  final String paymentStatus;
  final double outstanding;
  final bool supportPlan;
  final List<Guardian> guardians;
  final String email;
  final String address;

  Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.initials,
    required this.grade,
    required this.section,
    required this.homeroom,
    required this.nationality,
    required this.languages,
    required this.gender,
    required this.dob,
    required this.age,
    required this.enrolled,
    required this.status,
    required this.attendanceRate,
    required this.gpa,
    required this.paymentStatus,
    required this.outstanding,
    required this.supportPlan,
    required this.guardians,
    required this.email,
    required this.address,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      fullName: json['fullName'] as String,
      initials: json['initials'] as String,
      grade: json['grade'] as String,
      section: json['section'] as String,
      homeroom: json['homeroom'] as String,
      nationality: json['nationality'] as String,
      languages: List<String>.from(json['languages']),
      gender: json['gender'] as String,
      dob: json['dob'] as String,
      age: json['age'] as int,
      enrolled: json['enrolled'] as String,
      status: json['status'] as String,
      attendanceRate: json['attendanceRate'] as int,
      gpa: (json['gpa'] as num).toDouble(),
      paymentStatus: json['paymentStatus'] as String,
      outstanding: (json['outstanding'] as num).toDouble(),
      supportPlan: json['supportPlan'] as bool,
      guardians: (json['guardians'] as List).map((x) => Guardian.fromJson(x)).toList(),
      email: json['email'] as String,
      address: json['address'] as String,
    );
  }
}

class StudentDetails {
  final Student student;
  final List<GradeEntry> grades;
  final List<PaymentEntry> payments;

  StudentDetails({required this.student, required this.grades, required this.payments});

  factory StudentDetails.fromJson(Map<String, dynamic> json) {
    return StudentDetails(
      student: Student.fromJson(json['student']),
      grades: (json['grades'] as List).map((x) => GradeEntry.fromJson(x)).toList(),
      payments: (json['payments'] as List).map((x) => PaymentEntry.fromJson(x)).toList(),
    );
  }
}
