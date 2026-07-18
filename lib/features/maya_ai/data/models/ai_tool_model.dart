import 'package:flutter/material.dart';

class AiToolInputField {
  final String key;
  final String label;
  final String hint;
  final bool required;
  final String type; // 'text', 'textarea', 'select'
  final List<String>? options;

  const AiToolInputField({
    required this.key,
    required this.label,
    required this.hint,
    required this.required,
    required this.type,
    this.options,
  });
}

class AiTool {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final List<String> requiredRoles; // empty = all roles
  final List<AiToolInputField> inputFields;
  final String category;
  final String outputDescription;

  const AiTool({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.requiredRoles,
    required this.inputFields,
    required this.category,
    required this.outputDescription,
  });
}

enum AiToolResultStatus { success, failed, running }

class AiToolResult {
  final String toolId;
  final String toolName;
  final Map<String, String> input;
  final String output;
  final DateTime timestamp;
  final AiToolResultStatus status;
  final String? errorMessage;

  const AiToolResult({
    required this.toolId,
    required this.toolName,
    required this.input,
    required this.output,
    required this.timestamp,
    required this.status,
    this.errorMessage,
  });

  factory AiToolResult.fromJson(Map<String, dynamic> json) {
    AiToolResultStatus status;
    switch (json['status'] as String? ?? 'success') {
      case 'failed':
        status = AiToolResultStatus.failed;
        break;
      case 'running':
        status = AiToolResultStatus.running;
        break;
      default:
        status = AiToolResultStatus.success;
    }

    return AiToolResult(
      toolId: json['toolId'] as String? ?? '',
      toolName: json['toolName'] as String? ?? '',
      input: Map<String, String>.from(json['input'] as Map? ?? {}),
      output: json['output'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      status: status,
      errorMessage: json['errorMessage'] as String?,
    );
  }
}

// Predefined tools available in the system
class AiToolRegistry {
  static const List<AiTool> allTools = [
    AiTool(
      id: 'student_summary',
      name: 'Summarize Student',
      description: 'Generate a comprehensive summary of a student\'s academic performance, attendance, and support needs.',
      icon: Icons.person_search_outlined,
      requiredRoles: [],
      category: 'Students',
      outputDescription: 'Student overview report',
      inputFields: [
        AiToolInputField(
          key: 'studentName',
          label: 'Student Name',
          hint: 'Enter student name or ID',
          required: true,
          type: 'text',
        ),
      ],
    ),
    AiTool(
      id: 'academic_analysis',
      name: 'Analyze Academic Progress',
      description: 'Analyze academic trends for a class or grade level and identify students needing support.',
      icon: Icons.analytics_outlined,
      requiredRoles: ['admin', 'teacher'],
      category: 'Academics',
      outputDescription: 'Performance analysis with recommendations',
      inputFields: [
        AiToolInputField(
          key: 'gradeLevel',
          label: 'Grade / Class',
          hint: 'e.g. Grade 6 or Grade 6 Mathematics',
          required: true,
          type: 'text',
        ),
        AiToolInputField(
          key: 'term',
          label: 'Term',
          hint: 'e.g. Term 2',
          required: false,
          type: 'text',
        ),
      ],
    ),
    AiTool(
      id: 'attendance_patterns',
      name: 'Attendance Pattern Analysis',
      description: 'Identify chronic absenteeism patterns, at-risk students, and recommend intervention strategies.',
      icon: Icons.fact_check_outlined,
      requiredRoles: ['admin', 'teacher'],
      category: 'Attendance',
      outputDescription: 'Attendance risk report',
      inputFields: [
        AiToolInputField(
          key: 'scope',
          label: 'Scope',
          hint: 'e.g. All students, Grade 8, or a specific class',
          required: true,
          type: 'text',
        ),
      ],
    ),
    AiTool(
      id: 'report_draft',
      name: 'Generate Report Draft',
      description: 'Draft a progress report or assessment summary based on current data.',
      icon: Icons.description_outlined,
      requiredRoles: ['admin', 'teacher'],
      category: 'Reports',
      outputDescription: 'Report draft document',
      inputFields: [
        AiToolInputField(
          key: 'reportType',
          label: 'Report Type',
          hint: 'e.g. Progress Report, Term Summary',
          required: true,
          type: 'select',
          options: ['Progress Report', 'Term Summary', 'Incident Summary', 'Parent Communication'],
        ),
        AiToolInputField(
          key: 'subject',
          label: 'Subject or Student',
          hint: 'Who or what is this report about?',
          required: true,
          type: 'text',
        ),
      ],
    ),
    AiTool(
      id: 'intervention_strategy',
      name: 'Suggest Intervention',
      description: 'Based on student data, suggest targeted intervention strategies and support plans.',
      icon: Icons.support_outlined,
      requiredRoles: ['admin', 'teacher', 'counselor'],
      category: 'Support',
      outputDescription: 'Intervention recommendations',
      inputFields: [
        AiToolInputField(
          key: 'concern',
          label: 'Area of Concern',
          hint: 'e.g. low attendance, failing grades, behavioral issues',
          required: true,
          type: 'textarea',
        ),
        AiToolInputField(
          key: 'studentInfo',
          label: 'Student Context',
          hint: 'Brief background (optional)',
          required: false,
          type: 'textarea',
        ),
      ],
    ),
    AiTool(
      id: 'admin_summary',
      name: 'Administrative Summary',
      description: 'Generate an executive summary of current school operations, KPIs, and pending actions.',
      icon: Icons.summarize_outlined,
      requiredRoles: ['admin'],
      category: 'Administration',
      outputDescription: 'Executive summary',
      inputFields: [
        AiToolInputField(
          key: 'focus',
          label: 'Focus Area',
          hint: 'e.g. Financial, Academic, Attendance, Overall',
          required: false,
          type: 'select',
          options: ['Overall', 'Academic', 'Attendance', 'Financial', 'Staff'],
        ),
      ],
    ),
    AiTool(
      id: 'trend_explanation',
      name: 'Explain Student Trends',
      description: 'Get a plain-language explanation of observed trends in student data.',
      icon: Icons.trending_up_outlined,
      requiredRoles: [],
      category: 'Insights',
      outputDescription: 'Trend explanation',
      inputFields: [
        AiToolInputField(
          key: 'trend',
          label: 'Describe the Trend',
          hint: 'e.g. Grade 6 math scores dropped 12% this term',
          required: true,
          type: 'textarea',
        ),
      ],
    ),
  ];
}
