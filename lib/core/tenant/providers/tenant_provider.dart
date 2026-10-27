import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';
import 'package:maya_flutter/core/tenant/services/organization_service.dart';
import 'package:maya_flutter/core/tenant/services/tenant_service.dart';
import 'package:maya_flutter/core/tenant/services/branding_service.dart';
import 'package:maya_flutter/core/tenant/services/feature_service.dart';

// ─── Current Active Tenant State & Notifier ──────────────────────────────────

class TenantNotifier extends StateNotifier<Organization> {
  final TenantService _tenantService;
  final OrganizationService _orgService;
  final Ref _ref;

  TenantNotifier(this._tenantService, this._orgService, this._ref)
      : super(Organization.defaultMaya) {
    _init();
  }

  OrganizationService get organizationService => _orgService;

  Future<void> _init() async {
    final active = await _tenantService.initialize();
    state = active;
  }

  Future<void> switchTenant(String organizationId) async {
    final switched = await _tenantService.switchTenant(organizationId);
    state = switched;
    // Refresh organizations list
    _ref.invalidate(organizationsListProvider);
  }

  Future<void> updateTenant(Organization updated) async {
    await _tenantService.updateCurrentTenant(updated);
    state = updated;
    _ref.invalidate(organizationsListProvider);
  }

  Future<void> updateFeatures(FeatureConfig features) async {
    final updated = state.copyWith(features: features);
    await updateTenant(updated);
  }

  Future<void> updateBranding(BrandingConfig branding) async {
    final updated = state.copyWith(branding: branding);
    await updateTenant(updated);
  }

  Future<void> resetToMaya() async {
    await _tenantService.resetToDefault();
    state = Organization.defaultMaya;
    _ref.invalidate(organizationsListProvider);
  }
}

final tenantProvider = StateNotifierProvider<TenantNotifier, Organization>((ref) {
  final tenantService = ref.watch(tenantServiceProvider);
  final orgService = ref.watch(organizationServiceProvider);
  return TenantNotifier(tenantService, orgService, ref);
});

// ─── All Organizations List Provider ─────────────────────────────────────────

final organizationsListProvider = FutureProvider<List<Organization>>((ref) async {
  final orgService = ref.watch(organizationServiceProvider);
  return await orgService.getAllOrganizations();
});

// ─── Granular Tenant Derived Providers ───────────────────────────────────────

final tenantFeaturesProvider = Provider<FeatureConfig>((ref) {
  return ref.watch(tenantProvider).features;
});

final tenantBrandingProvider = Provider<BrandingConfig>((ref) {
  return ref.watch(tenantProvider).branding;
});

final isModuleEnabledProvider = Provider.family<bool, String>((ref, moduleKey) {
  final features = ref.watch(tenantFeaturesProvider);
  final featureService = ref.watch(featureServiceProvider);
  return featureService.isModuleEnabled(features, moduleKey);
});

// ─── Dynamic Theme Providers Based on Tenant Branding ────────────────────────

final dynamicLightTheme = Provider<ThemeData>((ref) {
  final branding = ref.watch(tenantBrandingProvider);
  final brandingService = ref.watch(brandingServiceProvider);
  return brandingService.buildLightTheme(branding);
});

final dynamicDarkTheme = Provider<ThemeData>((ref) {
  final branding = ref.watch(tenantBrandingProvider);
  final brandingService = ref.watch(brandingServiceProvider);
  return brandingService.buildDarkTheme(branding);
});
