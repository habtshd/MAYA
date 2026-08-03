import os

replacements = {
    "package:maya_flutter/shared/features/maya_ai/": "package:maya_flutter/portal/admin/home/maya_ai/",
    "package:maya_flutter/shared/features/announcements/": "package:maya_flutter/portal/admin/home/announcements/",
    "package:maya_flutter/shared/features/notifications/": "package:maya_flutter/portal/admin/home/notifications/",

    "package:maya_flutter/portal/hr/staff/": "package:maya_flutter/portal/admin/people/staff/",
    "package:maya_flutter/portal/student/": "package:maya_flutter/portal/admin/people/students/",
    "package:maya_flutter/portal/parent/": "package:maya_flutter/portal/admin/people/parents/",
    "package:maya_flutter/portal/operations/visitors/": "package:maya_flutter/portal/admin/people/visitors/",

    "package:maya_flutter/portal/teacher/classes/": "package:maya_flutter/portal/admin/academics/classes/",
    "package:maya_flutter/portal/teacher/exams/": "package:maya_flutter/portal/admin/academics/exams/",
    "package:maya_flutter/portal/teacher/grades/": "package:maya_flutter/portal/admin/academics/grades/",
    "package:maya_flutter/portal/teacher/assignments/": "package:maya_flutter/portal/admin/academics/assignments/",
    "package:maya_flutter/portal/teacher/attendance/": "package:maya_flutter/portal/admin/academics/attendance/",
    "package:maya_flutter/portal/teacher/timetable/": "package:maya_flutter/portal/admin/academics/timetable/",
    "package:maya_flutter/shared/features/calendar/": "package:maya_flutter/portal/admin/academics/calendar/",

    "package:maya_flutter/portal/elearning/": "package:maya_flutter/portal/admin/online_learn/elearning/",
    "package:maya_flutter/portal/finance/payments/": "package:maya_flutter/portal/admin/payment/payments/",
    "package:maya_flutter/portal/hr/payroll/": "package:maya_flutter/portal/admin/payment/payroll/",

    "package:maya_flutter/portal/operations/hostel/": "package:maya_flutter/portal/admin/facility/hostel/",
    "package:maya_flutter/portal/operations/canteen/": "package:maya_flutter/portal/admin/facility/canteen/",
    "package:maya_flutter/portal/librarian/": "package:maya_flutter/portal/admin/facility/library/",

    "package:maya_flutter/portal/teacher/discipline/": "package:maya_flutter/portal/admin/service/discipline/",
    "package:maya_flutter/shared/features/support/": "package:maya_flutter/portal/admin/service/support/",
    "package:maya_flutter/shared/features/communication/": "package:maya_flutter/portal/admin/service/communication/",

    "package:maya_flutter/portal/operations/inventory/": "package:maya_flutter/portal/admin/operations/inventory/",
    "package:maya_flutter/shared/features/documents/": "package:maya_flutter/portal/admin/reports/documents/",
    "package:maya_flutter/portal/transport/": "package:maya_flutter/portal/admin/transport/transport_module/",
    "package:maya_flutter/portal/teacher/": "package:maya_flutter/portal/admin/people/teachers/",
}

# sort by length descending to replace most specific first
sorted_replacements = dict(sorted(replacements.items(), key=lambda item: len(item[0]), reverse=True))

def process_directory(directory):
    for root, _, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                try:
                    with open(filepath, 'r', encoding='utf-8') as f:
                        content = f.read()
                    
                    new_content = content
                    for old, new in sorted_replacements.items():
                        new_content = new_content.replace(old, new)
                    
                    if new_content != content:
                        with open(filepath, 'w', encoding='utf-8') as f:
                            f.write(new_content)
                        print(f"Updated {filepath}")
                except Exception as e:
                    print(f"Failed to process {filepath}: {e}")

if __name__ == "__main__":
    process_directory('lib')
    print("Done!")
