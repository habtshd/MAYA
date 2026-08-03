$replacements = [ordered]@{
    "package:maya_flutter/shared/features/maya_ai/" = "package:maya_flutter/portal/admin/home/maya_ai/"
    "package:maya_flutter/shared/features/announcements/" = "package:maya_flutter/portal/admin/home/announcements/"
    "package:maya_flutter/shared/features/notifications/" = "package:maya_flutter/portal/admin/home/notifications/"
    
    "package:maya_flutter/portal/hr/staff/" = "package:maya_flutter/portal/admin/people/staff/"
    "package:maya_flutter/portal/student/" = "package:maya_flutter/portal/admin/people/students/"
    "package:maya_flutter/portal/parent/" = "package:maya_flutter/portal/admin/people/parents/"
    "package:maya_flutter/portal/operations/visitors/" = "package:maya_flutter/portal/admin/people/visitors/"
    
    "package:maya_flutter/portal/teacher/classes/" = "package:maya_flutter/portal/admin/academics/classes/"
    "package:maya_flutter/portal/teacher/exams/" = "package:maya_flutter/portal/admin/academics/exams/"
    "package:maya_flutter/portal/teacher/grades/" = "package:maya_flutter/portal/admin/academics/grades/"
    "package:maya_flutter/portal/teacher/assignments/" = "package:maya_flutter/portal/admin/academics/assignments/"
    "package:maya_flutter/portal/teacher/attendance/" = "package:maya_flutter/portal/admin/academics/attendance/"
    "package:maya_flutter/portal/teacher/timetable/" = "package:maya_flutter/portal/admin/academics/timetable/"
    "package:maya_flutter/shared/features/calendar/" = "package:maya_flutter/portal/admin/academics/calendar/"
    
    "package:maya_flutter/portal/elearning/" = "package:maya_flutter/portal/admin/online_learn/elearning/"
    "package:maya_flutter/portal/finance/payments/" = "package:maya_flutter/portal/admin/payment/payments/"
    "package:maya_flutter/portal/hr/payroll/" = "package:maya_flutter/portal/admin/payment/payroll/"
    
    "package:maya_flutter/portal/operations/hostel/" = "package:maya_flutter/portal/admin/facility/hostel/"
    "package:maya_flutter/portal/operations/canteen/" = "package:maya_flutter/portal/admin/facility/canteen/"
    "package:maya_flutter/portal/librarian/" = "package:maya_flutter/portal/admin/facility/library/"
    
    "package:maya_flutter/portal/teacher/discipline/" = "package:maya_flutter/portal/admin/service/discipline/"
    "package:maya_flutter/shared/features/support/" = "package:maya_flutter/portal/admin/service/support/"
    "package:maya_flutter/shared/features/communication/" = "package:maya_flutter/portal/admin/service/communication/"
    
    "package:maya_flutter/portal/operations/inventory/" = "package:maya_flutter/portal/admin/operations/inventory/"
    "package:maya_flutter/shared/features/documents/" = "package:maya_flutter/portal/admin/reports/documents/"
    "package:maya_flutter/portal/transport/" = "package:maya_flutter/portal/admin/transport/transport_module/"
    "package:maya_flutter/portal/teacher/" = "package:maya_flutter/portal/admin/people/teachers/"
}

$files = Get-ChildItem -Path "lib" -Filter "*.dart" -Recurse

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    $newContent = $content
    
    foreach ($key in $replacements.Keys) {
        $value = $replacements[$key]
        $newContent = $newContent -replace [regex]::Escape($key), $value
    }
    
    if ($content -ne $newContent) {
        Set-Content -Path $file.FullName -Value $newContent -NoNewline
        Write-Host "Updated $($file.FullName)"
    }
}
Write-Host "Done!"
