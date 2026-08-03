$file = "lib\shared\menu\sidebar_config.dart"
$content = Get-Content $file -Raw

# Add const to all SidebarSection and SidebarItem in the admin block (and others)
$content = $content -replace "SidebarSection\(", "const SidebarSection("
$content = $content -replace "SidebarItem\(", "const SidebarItem("

# Remove const from the specific non-const items
$content = $content -replace "const SidebarItem\(title: 'MayaAI'", "SidebarItem(title: 'MayaAI'"
$content = $content -replace "const SidebarSection\(\s*title: 'Home',\s*icon: Icons.home_outlined,\s*items: \[", "SidebarSection(title: 'Home', icon: Icons.home_outlined, items: ["

# Remove double consts just in case
$content = $content -replace "const const", "const"

Set-Content -Path $file -Value $content -NoNewline
Write-Host "Fixed consts!"
