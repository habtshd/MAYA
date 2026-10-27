import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';
import 'package:maya_flutter/core/tenant/models/tenant_audit_log.dart';

final organizationServiceProvider = Provider<OrganizationService>((ref) {
  return OrganizationService();
});

class OrganizationService {
  static const String _storageKey = 'multi_tenant_organizations_v1';
  static const String _auditStorageKey = 'multi_tenant_audit_logs_v1';

  final List<Organization> _inMemoryOrgs = [];
  final List<TenantAuditLog> _inMemoryAuditLogs = [];
  bool _initialized = false;

  OrganizationService() {
    _initDefaultOrganizations();
  }

  void _initDefaultOrganizations() {
    _inMemoryOrgs.clear();
    // Default 1: Maya International School
    _inMemoryOrgs.add(Organization.defaultMaya);

    // Default 2: Brightside International School (demonstration of multi-tenant capability)
    _inMemoryOrgs.add(
      const Organization(
        id: 'org-brightside-002',
        name: 'Brightside International School',
        logo: 'assets/images/logo.png',
        favicon: 'assets/images/logo.png',
        primaryColor: '#0284C7', // Royal Sky Blue
        secondaryColor: '#0F172A', // Slate 900
        accentColor: '#38BDF8', // Light sky
        address: '450 Global Avenue, Silicon Valley',
        phone: '+1 (555) 987-6543',
        email: 'admissions@brightside.edu',
        website: 'https://brightside.edu',
        timezone: 'UTC-5',
        currency: 'USD',
        language: 'en',
        schoolType: 'international_school',
        status: 'active',
        createdAt: '2025-06-01T00:00:00Z',
        updatedAt: '2025-06-01T00:00:00Z',
        branding: BrandingConfig(
          logo: 'assets/images/logo.png',
          favicon: 'assets/images/logo.png',
          primaryColorHex: '#0284C7',
          secondaryColorHex: '#0F172A',
          accentColorHex: '#38BDF8',
          fontFamily: 'Inter',
        ),
        features: FeatureConfig(
          library: true,
          transportation: true,
          hostel: false, // Hostel disabled for demonstration
          canteen: true,
          laboratories: true,
          aiAssistant: true,
        ),
      ),
    );

    // Default 3: Oakwood Academy
    _inMemoryOrgs.add(
      const Organization(
        id: 'org-oakwood-003',
        name: 'Oakwood International Academy',
        logo: 'assets/images/logo.png',
        favicon: 'assets/images/logo.png',
        primaryColor: '#15803D', // Emerald Green
        secondaryColor: '#14532D', // Forest Green
        accentColor: '#4ADE80', // Mint Accent
        address: '88 Heritage Way, Cambridge',
        phone: '+44 20 7946 0991',
        email: 'contact@oakwoodacademy.org',
        website: 'https://oakwoodacademy.org',
        timezone: 'UTC+0',
        currency: 'GBP',
        language: 'en',
        schoolType: 'international_school',
        status: 'active',
        createdAt: '2025-08-15T00:00:00Z',
        updatedAt: '2025-08-15T00:00:00Z',
        branding: BrandingConfig(
          logo: 'assets/images/logo.png',
          favicon: 'assets/images/logo.png',
          primaryColorHex: '#15803D',
          secondaryColorHex: '#14532D',
          accentColorHex: '#4ADE80',
          fontFamily: 'Inter',
        ),
        features: FeatureConfig(
          transportation: false, // Transport disabled for demonstration
          library: true,
          hostel: true,
          canteen: true,
          elearning: true,
        ),
      ),
    );
  }

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedJson = prefs.getString(_storageKey);
      if (storedJson != null && storedJson.isNotEmpty) {
        final List<dynamic> list = jsonDecode(storedJson) as List<dynamic>;
        final loaded = list
            .map((item) => Organization.fromJson(item as Map<String, dynamic>))
            .toList();

        if (loaded.isNotEmpty) {
          _inMemoryOrgs.clear();
          _inMemoryOrgs.addAll(loaded);
          // Always ensure Maya is present as default
          if (!_inMemoryOrgs.any((o) => o.id == Organization.defaultMaya.id)) {
            _inMemoryOrgs.insert(0, Organization.defaultMaya);
          }
        }
      }

      final storedAudits = prefs.getString(_auditStorageKey);
      if (storedAudits != null && storedAudits.isNotEmpty) {
        final List<dynamic> aList = jsonDecode(storedAudits) as List<dynamic>;
        _inMemoryAuditLogs.clear();
        _inMemoryAuditLogs.addAll(
          aList.map((x) => TenantAuditLog.fromJson(x as Map<String, dynamic>)),
        );
      }
    } catch (_) {}
    _initialized = true;
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final orgsJson = jsonEncode(_inMemoryOrgs.map((o) => o.toJson()).toList());
      await prefs.setString(_storageKey, orgsJson);

      final auditsJson = jsonEncode(_inMemoryAuditLogs.map((a) => a.toJson()).toList());
      await prefs.setString(_auditStorageKey, auditsJson);
    } catch (_) {}
  }

  Future<List<Organization>> getAllOrganizations() async {
    await ensureInitialized();
    return List.unmodifiable(_inMemoryOrgs);
  }

  Future<Organization?> getOrganizationById(String id) async {
    await ensureInitialized();
    try {
      return _inMemoryOrgs.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Organization> createOrganization({
    required String name,
    required String schoolType,
    String? logo,
    String? primaryColor,
    String? secondaryColor,
    String? accentColor,
    String? address,
    String? phone,
    String? email,
    String? website,
    String? timezone,
    String? currency,
    String? language,
    FeatureConfig? features,
    String actorId = 'system',
    String actorName = 'Platform Admin',
  }) async {
    await ensureInitialized();
    final newId = 'org-${DateTime.now().millisecondsSinceEpoch}';
    final pColor = primaryColor ?? '#2563EB';
    final sColor = secondaryColor ?? '#1E293B';
    final aColor = accentColor ?? '#60A5FA';
    final branding = BrandingConfig(
      logo: logo ?? 'assets/images/logo.png',
      favicon: logo ?? 'assets/images/logo.png',
      primaryColorHex: pColor,
      secondaryColorHex: sColor,
      accentColorHex: aColor,
    );

    final org = Organization(
      id: newId,
      name: name,
      schoolType: schoolType,
      logo: branding.logo,
      favicon: branding.favicon,
      primaryColor: pColor,
      secondaryColor: sColor,
      accentColor: aColor,
      address: address ?? '',
      phone: phone ?? '',
      email: email ?? '',
      website: website ?? '',
      timezone: timezone ?? 'UTC',
      currency: currency ?? 'USD',
      language: language ?? 'en',
      status: 'active',
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
      branding: branding,
      features: features ?? const FeatureConfig(),
    );

    _inMemoryOrgs.add(org);

    _addAudit(TenantAuditLog(
      id: 'audit-${DateTime.now().millisecondsSinceEpoch}',
      organizationId: org.id,
      organizationName: org.name,
      actorId: actorId,
      actorName: actorName,
      action: 'ORGANIZATION_CREATED',
      details: 'Created organization "${org.name}" with school type "$schoolType".',
      timestamp: DateTime.now(),
    ));

    await _persist();
    return org;
  }

  Future<Organization> updateOrganization(
    Organization updatedOrg, {
    String actorId = 'system',
    String actorName = 'Platform Admin',
  }) async {
    await ensureInitialized();
    final index = _inMemoryOrgs.indexWhere((o) => o.id == updatedOrg.id);
    if (index == -1) {
      throw Exception('Organization not found: ${updatedOrg.id}');
    }

    final savedOrg = updatedOrg.copyWith(
      updatedAt: DateTime.now().toIso8601String(),
    );
    _inMemoryOrgs[index] = savedOrg;

    _addAudit(TenantAuditLog(
      id: 'audit-${DateTime.now().millisecondsSinceEpoch}',
      organizationId: savedOrg.id,
      organizationName: savedOrg.name,
      actorId: actorId,
      actorName: actorName,
      action: 'ORGANIZATION_UPDATED',
      details: 'Updated configuration and branding for "${savedOrg.name}".',
      timestamp: DateTime.now(),
    ));

    await _persist();
    return savedOrg;
  }

  Future<void> toggleOrganizationStatus(
    String id, {
    String actorId = 'system',
    String actorName = 'Platform Admin',
  }) async {
    await ensureInitialized();
    final index = _inMemoryOrgs.indexWhere((o) => o.id == id);
    if (index == -1) return;
    final current = _inMemoryOrgs[index];
    final newStatus = current.status == 'active' ? 'inactive' : 'active';
    _inMemoryOrgs[index] = current.copyWith(status: newStatus);

    _addAudit(TenantAuditLog(
      id: 'audit-${DateTime.now().millisecondsSinceEpoch}',
      organizationId: current.id,
      organizationName: current.name,
      actorId: actorId,
      actorName: actorName,
      action: 'STATUS_CHANGED',
      details: 'Status changed from "${current.status}" to "$newStatus".',
      timestamp: DateTime.now(),
    ));

    await _persist();
  }

  List<TenantAuditLog> getAuditLogs({String? organizationId}) {
    if (organizationId == null) {
      return List.unmodifiable(_inMemoryAuditLogs);
    }
    return _inMemoryAuditLogs.where((a) => a.organizationId == organizationId).toList();
  }

  void _addAudit(TenantAuditLog log) {
    _inMemoryAuditLogs.insert(0, log);
    if (_inMemoryAuditLogs.length > 200) {
      _inMemoryAuditLogs.removeLast();
    }
  }
}
