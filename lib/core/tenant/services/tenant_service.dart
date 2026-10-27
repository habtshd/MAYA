import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';
import 'package:maya_flutter/core/tenant/services/organization_service.dart';
import 'package:maya_flutter/core/storage/secure_storage_service.dart';

final tenantServiceProvider = Provider<TenantService>((ref) {
  final orgService = ref.watch(organizationServiceProvider);
  final storage = ref.watch(secureStorageProvider);
  return TenantService(orgService, storage);
});

class TenantService {
  final OrganizationService _orgService;
  final SecureStorageService _storage;

  Organization _currentTenant = Organization.defaultMaya;

  TenantService(this._orgService, this._storage);

  Organization get currentTenant => _currentTenant;

  Future<Organization> initialize() async {
    await _orgService.ensureInitialized();
    final savedTenantId = await _storage.readTenantId();
    if (savedTenantId != null && savedTenantId.isNotEmpty) {
      final org = await _orgService.getOrganizationById(savedTenantId);
      if (org != null) {
        _currentTenant = org;
        return _currentTenant;
      }
    }
    _currentTenant = Organization.defaultMaya;
    return _currentTenant;
  }

  Future<Organization> switchTenant(String organizationId) async {
    await _orgService.ensureInitialized();
    final org = await _orgService.getOrganizationById(organizationId);
    if (org == null) {
      throw Exception('Organization not found: $organizationId');
    }
    _currentTenant = org;
    await _storage.writeTenantId(org.id);
    return _currentTenant;
  }

  Future<void> updateCurrentTenant(Organization updated) async {
    final saved = await _orgService.updateOrganization(updated);
    if (saved.id == _currentTenant.id) {
      _currentTenant = saved;
    }
  }

  Future<void> resetToDefault() async {
    _currentTenant = Organization.defaultMaya;
    await _storage.writeTenantId(Organization.defaultMaya.id);
  }
}
