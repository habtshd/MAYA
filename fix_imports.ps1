$replacements = [ordered]@{
    "package:maya_flutter/portal/admin/people/teachers/" = "package:maya_flutter/portal/teacher/"
    "package:maya_flutter/portal/admin/people/students/" = "package:maya_flutter/portal/student/"
    "package:maya_flutter/portal/admin/people/parents/" = "package:maya_flutter/portal/parent/"
    "package:maya_flutter/portal/admin/online_learn/elearning/" = "package:maya_flutter/portal/elearning/"
    "package:maya_flutter/portal/admin/facility/library/" = "package:maya_flutter/portal/librarian/"
    "package:maya_flutter/portal/admin/transport/transport_module/" = "package:maya_flutter/portal/transport/"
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
