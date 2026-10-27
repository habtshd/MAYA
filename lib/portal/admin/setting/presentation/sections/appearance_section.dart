import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/theme_provider.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_card.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_branding_logo.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_ai_logo.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/free_move_color_board.dart';

class AppearanceSection extends ConsumerStatefulWidget {
  const AppearanceSection({super.key});

  @override
  ConsumerState<AppearanceSection> createState() => _AppearanceSectionState();
}

class _AppearanceSectionState extends ConsumerState<AppearanceSection> {
  late TextEditingController _logoCtrl;
  late TextEditingController _aiLogoCtrl;
  late TextEditingController _primaryHexCtrl;
  late TextEditingController _secondaryHexCtrl;
  late TextEditingController _accentHexCtrl;
  late TextEditingController _headerHexCtrl;
  late TextEditingController _sidebarHexCtrl;
  late TextEditingController _buttonHexCtrl;
  late TextEditingController _buttonTextHexCtrl;
  late TextEditingController _textHexCtrl;
  late TextEditingController _iconHexCtrl;

  int _selectedColorStudioRole = 0;

  @override
  void initState() {
    super.initState();
    final branding = ref.read(tenantProvider).branding;
    _logoCtrl = TextEditingController(text: branding.logo);
    _aiLogoCtrl = TextEditingController(text: branding.aiLogo);
    _primaryHexCtrl = TextEditingController(text: branding.primaryColorHex);
    _secondaryHexCtrl = TextEditingController(text: branding.secondaryColorHex);
    _accentHexCtrl = TextEditingController(text: branding.accentColorHex);
    _headerHexCtrl = TextEditingController(text: branding.headerBackgroundColor);
    _sidebarHexCtrl = TextEditingController(text: branding.sidebarBackgroundColor);
    _buttonHexCtrl = TextEditingController(text: branding.buttonColorHex);
    _buttonTextHexCtrl = TextEditingController(text: branding.buttonTextColorHex);
    _textHexCtrl = TextEditingController(text: branding.textColorHex);
    _iconHexCtrl = TextEditingController(text: branding.iconColorHex);
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _aiLogoCtrl.dispose();
    _primaryHexCtrl.dispose();
    _secondaryHexCtrl.dispose();
    _accentHexCtrl.dispose();
    _headerHexCtrl.dispose();
    _sidebarHexCtrl.dispose();
    _buttonHexCtrl.dispose();
    _buttonTextHexCtrl.dispose();
    _textHexCtrl.dispose();
    _iconHexCtrl.dispose();
    super.dispose();
  }

  Color _parseHex(String hex, Color fallback) {
    try {
      String clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) clean = 'ff$clean';
      return Color(int.parse(clean, radix: 16));
    } catch (_) {
      return fallback;
    }
  }

  Future<void> _applyBrandingChanges() async {
    final currentBranding = ref.read(tenantProvider).branding;
    final updated = currentBranding.copyWith(
      logo: _logoCtrl.text.trim(),
      aiLogo: _aiLogoCtrl.text.trim(),
      primaryColorHex: _primaryHexCtrl.text.trim(),
      secondaryColorHex: _secondaryHexCtrl.text.trim(),
      accentColorHex: _accentHexCtrl.text.trim(),
      headerBackgroundColor: _headerHexCtrl.text.trim(),
      sidebarBackgroundColor: _sidebarHexCtrl.text.trim(),
      buttonColorHex: _buttonHexCtrl.text.trim(),
      buttonTextColorHex: _buttonTextHexCtrl.text.trim(),
      textColorHex: _textHexCtrl.text.trim(),
      iconColorHex: _iconHexCtrl.text.trim(),
    );

    await ref.read(tenantProvider.notifier).updateBranding(updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Updated branding configuration for ${ref.read(tenantProvider).name}'),
          backgroundColor: updated.primaryColor,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _pickLogoFile(bool isAiLogo) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'webp', 'svg'],
        withData: true,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes != null) {
          final ext = (file.extension ?? 'png').toLowerCase();
          final mime = ext == 'jpg' ? 'jpeg' : ext;
          final base64Str = base64Encode(file.bytes!);
          final dataUri = 'data:image/$mime;base64,$base64Str';
          setState(() {
            if (isAiLogo) {
              _aiLogoCtrl.text = dataUri;
            } else {
              _logoCtrl.text = dataUri;
            }
          });
          _applyBrandingChanges();
        }
      }
    } catch (e) {
      debugPrint('File picker error: $e');
    }
  }

  Color _getCurrentStudioColor() {
    switch (_selectedColorStudioRole) {
      case 0:
        return _parseHex(_headerHexCtrl.text, Colors.white);
      case 1:
        return _parseHex(_sidebarHexCtrl.text, const Color(0xFFE4F0EE));
      case 2:
        return _parseHex(_buttonHexCtrl.text, _parseHex(_primaryHexCtrl.text, const Color(0xFFCD7F32)));
      case 3:
        return _parseHex(_buttonTextHexCtrl.text, Colors.white);
      case 4:
        return _parseHex(_textHexCtrl.text, const Color(0xFF0F172A));
      case 5:
        return _parseHex(_iconHexCtrl.text, _parseHex(_primaryHexCtrl.text, const Color(0xFFCD7F32)));
      case 6:
        return _parseHex(_primaryHexCtrl.text, const Color(0xFFCD7F32));
      case 7:
        return _parseHex(_secondaryHexCtrl.text, const Color(0xFF1B4332));
      case 8:
      default:
        return _parseHex(_accentHexCtrl.text, const Color(0xFFE58D52));
    }
  }

  void _onStudioColorHexChanged(String newHex) {
    setState(() {
      switch (_selectedColorStudioRole) {
        case 0:
          _headerHexCtrl.text = newHex;
          break;
        case 1:
          _sidebarHexCtrl.text = newHex;
          break;
        case 2:
          _buttonHexCtrl.text = newHex;
          break;
        case 3:
          _buttonTextHexCtrl.text = newHex;
          break;
        case 4:
          _textHexCtrl.text = newHex;
          break;
        case 5:
          _iconHexCtrl.text = newHex;
          break;
        case 6:
          _primaryHexCtrl.text = newHex;
          break;
        case 7:
          _secondaryHexCtrl.text = newHex;
          break;
        case 8:
          _accentHexCtrl.text = newHex;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeProvider);
    final tenant = ref.watch(tenantProvider);
    final branding = tenant.branding;

    final activePrimary = _parseHex(_primaryHexCtrl.text, branding.primaryColor);
    final activeHeader = _parseHex(_headerHexCtrl.text, Colors.white);
    final activeSidebar = _parseHex(_sidebarHexCtrl.text, const Color(0xFFE4F0EE));
    final activeButtonBg = _parseHex(_buttonHexCtrl.text, activePrimary);
    final activeButtonFg = _parseHex(_buttonTextHexCtrl.text, Colors.white);
    final activeText = _parseHex(_textHexCtrl.text, const Color(0xFF0F172A));
    final activeIcon = _parseHex(_iconHexCtrl.text, activePrimary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Live Branding Preview Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: activePrimary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: activePrimary.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              TenantBrandingLogo(tenant: tenant, size: 52),
              const SizedBox(width: 14),
              TenantAiLogo(
                logoPath: _aiLogoCtrl.text.isNotEmpty ? _aiLogoCtrl.text : _logoCtrl.text,
                primaryColor: activePrimary,
                accentColor: _parseHex(_accentHexCtrl.text, branding.accentColor),
                size: 52,
                showBadge: true,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tenant.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: activePrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Live Brand Palette · Header: ${_headerHexCtrl.text.isNotEmpty ? _headerHexCtrl.text : "Default"} · Sidebar: ${_sidebarHexCtrl.text.isNotEmpty ? _sidebarHexCtrl.text : "Default"} · Button: ${_buttonHexCtrl.text.isNotEmpty ? _buttonHexCtrl.text : "Primary"}',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _applyBrandingChanges,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Save & Apply All', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: activeButtonBg,
                  foregroundColor: activeButtonFg,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 2. School Logo & Emblem (Change Logo)
        SettingsCard(
          title: '1. School Logo & Crest',
          subtitle: 'Upload or configure the primary institution emblem used across navigation, logins, and reports.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Center(
                      child: TenantBrandingLogo(tenant: tenant, size: 60),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _logoCtrl,
                          decoration: InputDecoration(
                            labelText: 'Logo Asset Path or Image URL',
                            hintText: 'e.g. assets/images/logo.png or https://...',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.check_circle_outline),
                              tooltip: 'Apply Logo',
                              onPressed: _applyBrandingChanges,
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: activePrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.file_upload_outlined, size: 16),
                              label: const Text('Import Logo File...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              onPressed: () => _pickLogoFile(false),
                            ),
                            ActionChip(
                              avatar: const Icon(Icons.school, size: 14),
                              label: const Text('Classic Maya Logo', style: TextStyle(fontSize: 12)),
                              onPressed: () {
                                setState(() => _logoCtrl.text = 'assets/images/logo.png');
                                _applyBrandingChanges();
                              },
                            ),
                            ActionChip(
                              avatar: const Icon(Icons.auto_awesome, size: 14),
                              label: const Text('Modern Concept Logo', style: TextStyle(fontSize: 12)),
                              onPressed: () {
                                setState(() => _logoCtrl.text = 'assets/images/maya_logo_concept.png');
                                _applyBrandingChanges();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 3. AI Assistant Logo & Avatar (Change the Logo of AI)
        SettingsCard(
          title: '2. AI Assistant Logo & Avatar',
          subtitle: 'Customize the AI Assistant emblem. By default, it dynamically auto-derives from your school logo with glowing AI sparkles, or you can import a dedicated custom avatar.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
                    ),
                    child: TenantAiLogo(
                      logoPath: _aiLogoCtrl.text.isNotEmpty ? _aiLogoCtrl.text : _logoCtrl.text,
                      primaryColor: activePrimary,
                      accentColor: _parseHex(_accentHexCtrl.text, branding.accentColor),
                      size: 58,
                      showBadge: true,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _aiLogoCtrl.text.isNotEmpty
                                    ? Colors.blue.withValues(alpha: 0.1)
                                    : Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _aiLogoCtrl.text.isNotEmpty ? Icons.image_outlined : Icons.auto_awesome,
                                    size: 14,
                                    color: _aiLogoCtrl.text.isNotEmpty ? Colors.blue : Colors.green,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    _aiLogoCtrl.text.isNotEmpty
                                        ? 'Custom AI Emblem Active'
                                        : 'Auto-Derived from School Logo',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: _aiLogoCtrl.text.isNotEmpty ? Colors.blue : Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _aiLogoCtrl,
                          decoration: InputDecoration(
                            labelText: 'Dedicated AI Logo Asset Path or Image URL (Optional)',
                            hintText: 'Leave empty to auto-derive from School Logo',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.check_circle_outline),
                              tooltip: 'Apply AI Logo',
                              onPressed: _applyBrandingChanges,
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: activePrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.file_upload_outlined, size: 16),
                              label: const Text('Import Custom AI Logo...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              onPressed: () => _pickLogoFile(true),
                            ),
                            if (_aiLogoCtrl.text.isNotEmpty)
                              OutlinedButton.icon(
                                icon: const Icon(Icons.auto_awesome, size: 14),
                                label: const Text('Reset to School Logo', style: TextStyle(fontSize: 12)),
                                onPressed: () {
                                  setState(() => _aiLogoCtrl.text = '');
                                  _applyBrandingChanges();
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 4. Color & Visual Elements Studio (Header, Sidebar, Button, Text, Icon Colors)
        SettingsCard(
          title: '3. Platform Visual Elements Studio',
          subtitle: 'Configure Header, Sidebar ("Suder"), Button, Text, and Icon colors with real-time interactive preview.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selector Tabs for Color Roles
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildStudioRoleChip(0, 'Header Color', Icons.web_asset_rounded),
                  _buildStudioRoleChip(1, 'Sidebar ("Suder") Color', Icons.view_sidebar_rounded),
                  _buildStudioRoleChip(2, 'Button Background', Icons.smart_button_rounded),
                  _buildStudioRoleChip(3, 'Button Text Color', Icons.text_fields_rounded),
                  _buildStudioRoleChip(4, 'Main Text Color', Icons.title_rounded),
                  _buildStudioRoleChip(5, 'Icon Colors', Icons.palette_outlined),
                  _buildStudioRoleChip(6, 'Primary Brand', Icons.circle),
                  _buildStudioRoleChip(7, 'Secondary Brand', Icons.circle_outlined),
                  _buildStudioRoleChip(8, 'Accent Color', Icons.auto_awesome),
                ],
              ),
              const SizedBox(height: 18),

              // Free-Moving Color Board
              FreeMoveColorBoard(
                key: ValueKey(_selectedColorStudioRole),
                initialColor: _getCurrentStudioColor(),
                onColorChanged: (_) {},
                onHexChanged: _onStudioColorHexChanged,
              ),
              const SizedBox(height: 18),

              // Live UI Preview Board
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Live Interface Elements Preview:',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                    ),
                    const SizedBox(height: 12),
                    // Header Bar Preview
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: activeHeader,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.school, size: 20, color: activeIcon),
                          const SizedBox(width: 10),
                          Text('Header Bar: ${tenant.name}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: activeText)),
                          const Spacer(),
                          Icon(Icons.notifications_none, size: 20, color: activeIcon),
                          const SizedBox(width: 12),
                          Icon(Icons.person_outline, size: 20, color: activeIcon),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Sidebar + Button + Text row
                    Row(
                      children: [
                        // Sidebar Nav Item Preview
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: activeSidebar,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.dashboard_outlined, size: 18, color: activeIcon),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text('Sidebar Nav Item', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: activeText)),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Interactive Button Preview
                        ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.check_circle_outline, size: 16),
                          label: const Text('Action Button', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: activeButtonBg,
                            foregroundColor: activeButtonFg,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Apply Changes Button
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _applyBrandingChanges,
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Apply Colors & Branding Across Platform'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: activePrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 5. Sidebar Style Presets & Options
        SettingsCard(
          title: '4. Sidebar Presets & Behavior',
          subtitle: 'Quick style presets and navigation footer behavior.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildSidebarStyleOption(
                    id: 'sage',
                    title: 'Sage Green',
                    subtitle: 'Classic Maya pale green',
                    sampleColor: const Color(0xFFE4F0EE),
                    current: branding.sidebarStyle,
                  ),
                  const SizedBox(width: 12),
                  _buildSidebarStyleOption(
                    id: 'brand_tinted',
                    title: 'Brand Tinted',
                    subtitle: 'Subtle primary blend',
                    sampleColor: activePrimary.withValues(alpha: 0.1),
                    current: branding.sidebarStyle,
                  ),
                  const SizedBox(width: 12),
                  _buildSidebarStyleOption(
                    id: 'dark_contrast',
                    title: 'Dark Contrast',
                    subtitle: 'Deep slate modern look',
                    sampleColor: const Color(0xFF1E293B),
                    current: branding.sidebarStyle,
                  ),
                  const SizedBox(width: 12),
                  _buildSidebarStyleOption(
                    id: 'pure_white',
                    title: 'Pure White',
                    subtitle: 'Minimal clean aesthetic',
                    sampleColor: Colors.white,
                    current: branding.sidebarStyle,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show Academic Year & Term Footer in Sidebar', style: TextStyle(fontSize: 14)),
                subtitle: const Text('Displays "Academic year 2025/26 • Term 2" at the bottom of the navigation', style: TextStyle(fontSize: 12)),
                value: branding.showAcademicYearFooter,
                onChanged: (val) {
                  final updated = branding.copyWith(showAcademicYearFooter: val);
                  ref.read(tenantProvider.notifier).updateBranding(updated);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show Floating AI Assistant Button', style: TextStyle(fontSize: 14)),
                subtitle: const Text('Displays the quick school AI floating button in the bottom corner of portals', style: TextStyle(fontSize: 12)),
                value: branding.showAiButtonInHeader,
                onChanged: (val) {
                  final updated = branding.copyWith(showAiButtonInHeader: val);
                  ref.read(tenantProvider.notifier).updateBranding(updated);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 6. Theme Mode Preferences
        SettingsCard(
          title: '5. Display Mode',
          subtitle: 'Choose between Light Mode, Dark Mode, or matching operating system preferences.',
          child: Row(
            children: [
              _buildThemeCard(ThemeMode.light, 'Light Mode', Icons.light_mode_outlined, themeMode, branding),
              const SizedBox(width: 16),
              _buildThemeCard(ThemeMode.dark, 'Dark Mode', Icons.dark_mode_outlined, themeMode, branding),
              const SizedBox(width: 16),
              _buildThemeCard(ThemeMode.system, 'System Mode', Icons.settings_brightness_outlined, themeMode, branding),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStudioRoleChip(int role, String label, IconData icon) {
    final isSelected = _selectedColorStudioRole == role;
    final primary = _parseHex(_primaryHexCtrl.text, const Color(0xFFCD7F32));

    return InkWell(
      onTap: () => setState(() => _selectedColorStudioRole = role),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primary : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? primary : const Color(0xFFCBD5E1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isSelected ? Colors.white : const Color(0xFF475569)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarStyleOption({
    required String id,
    required String title,
    required String subtitle,
    required Color sampleColor,
    required String current,
  }) {
    final isSelected = current == id;
    final primary = _parseHex(_primaryHexCtrl.text, const Color(0xFFCD7F32));

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _sidebarHexCtrl.text = '');
          final updated = ref.read(tenantProvider).branding.copyWith(
            sidebarStyle: id,
            sidebarBackgroundColor: '',
          );
          ref.read(tenantProvider.notifier).updateBranding(updated);
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? primary.withValues(alpha: 0.08) : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? primary : Theme.of(context).dividerColor.withValues(alpha: 0.2),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: sampleColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.withValues(alpha: 0.4)),
                    ),
                  ),
                  const Spacer(),
                  if (isSelected) Icon(Icons.check_circle, size: 16, color: primary),
                ],
              ),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeCard(ThemeMode mode, String label, IconData icon, ThemeMode current, dynamic branding) {
    final isSelected = current == mode;
    final activeColor = _parseHex(_primaryHexCtrl.text, const Color(0xFFCD7F32));

    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref.read(themeProvider.notifier).setTheme(mode);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? activeColor : Theme.of(context).dividerColor.withValues(alpha: 0.2),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: isSelected ? activeColor : Theme.of(context).iconTheme.color?.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? activeColor : Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
