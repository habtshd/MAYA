import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/portal/admin/setting/data/models/settings_model.dart';
import 'package:maya_flutter/portal/admin/setting/data/repositories/settings_repository.dart';

// ─── Settings State ──────────────────────────────────────────────────────────

class SettingsState {
  final bool isLoading;
  final bool isSaving;
  final String? successMessage;
  final String? errorMessage;
  final UserPreferences userPreferences;
  final NotificationPreferences notificationPreferences;
  final OrganizationSettings organizationSettings;
  final List<IntegrationStatus> integrations;
  final List<ManagedUser> managedUsers;

  const SettingsState({
    this.isLoading = true,
    this.isSaving = false,
    this.successMessage,
    this.errorMessage,
    this.userPreferences = const UserPreferences(),
    this.notificationPreferences = const NotificationPreferences(),
    this.organizationSettings = const OrganizationSettings(),
    this.integrations = const [],
    this.managedUsers = const [],
  });

  SettingsState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? successMessage,
    String? errorMessage,
    UserPreferences? userPreferences,
    NotificationPreferences? notificationPreferences,
    OrganizationSettings? organizationSettings,
    List<IntegrationStatus>? integrations,
    List<ManagedUser>? managedUsers,
    bool clearSuccess = false,
    bool clearError = false,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      userPreferences: userPreferences ?? this.userPreferences,
      notificationPreferences:
          notificationPreferences ?? this.notificationPreferences,
      organizationSettings: organizationSettings ?? this.organizationSettings,
      integrations: integrations ?? this.integrations,
      managedUsers: managedUsers ?? this.managedUsers,
    );
  }
}

// ─── Settings Notifier ───────────────────────────────────────────────────────

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsRepository? _repo;

  SettingsNotifier() : super(const SettingsState()) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _repo = SettingsRepository(prefs);
    state = SettingsState(
      isLoading: false,
      userPreferences: _repo!.loadUserPreferences(),
      notificationPreferences: _repo!.loadNotificationPreferences(),
      organizationSettings: _repo!.loadOrganizationSettings(),
      integrations: _repo!.loadIntegrations(),
      managedUsers: _repo!.getManagedUsers(),
    );
  }

  // ─── User Preferences ────────────────────────────────────────────────────
  Future<void> saveUserPreferences(UserPreferences prefs) async {
    if (_repo == null) return;
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await _repo!.saveUserPreferences(prefs);
      state = state.copyWith(
        isSaving: false,
        userPreferences: prefs,
        successMessage: 'Preferences saved successfully.',
      );
      _clearSuccessAfterDelay();
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
  }

  // ─── Notification Preferences ────────────────────────────────────────────
  Future<void> saveNotificationPreferences(
      NotificationPreferences prefs) async {
    if (_repo == null) return;
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await _repo!.saveNotificationPreferences(prefs);
      state = state.copyWith(
        isSaving: false,
        notificationPreferences: prefs,
        successMessage: 'Notification settings saved.',
      );
      _clearSuccessAfterDelay();
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
  }

  // ─── Organization Settings ───────────────────────────────────────────────
  Future<void> saveOrganizationSettings(OrganizationSettings settings) async {
    if (_repo == null) return;
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await _repo!.saveOrganizationSettings(settings);
      state = state.copyWith(
        isSaving: false,
        organizationSettings: settings,
        successMessage: 'Organization settings saved.',
      );
      _clearSuccessAfterDelay();
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
    }
  }

  // ─── User Management ────────────────────────────────────────────────────
  Future<void> toggleUserActive(String userId) async {
    if (_repo == null) return;
    final users = state.managedUsers.map((u) {
      if (u.id == userId) return u.copyWith(isActive: !u.isActive);
      return u;
    }).toList();
    await _repo!.saveManagedUsers(users);
    state = state.copyWith(
        managedUsers: users, successMessage: 'User status updated.');
    _clearSuccessAfterDelay();
  }

  Future<void> changeUserRole(String userId, String newRole) async {
    if (_repo == null) return;
    final users = state.managedUsers.map((u) {
      if (u.id == userId) return u.copyWith(role: newRole);
      return u;
    }).toList();
    await _repo!.saveManagedUsers(users);
    state = state.copyWith(
        managedUsers: users, successMessage: 'Role updated successfully.');
    _clearSuccessAfterDelay();
  }

  // ─── Integrations ────────────────────────────────────────────────────────
  Future<void> toggleIntegration(String integrationId) async {
    if (_repo == null) return;
    final updated = state.integrations.map((i) {
      if (i.id == integrationId) {
        return i.copyWith(
          isConnected: !i.isConnected,
          lastSync: !i.isConnected ? 'Just now' : null,
        );
      }
      return i;
    }).toList();
    await _repo!.saveIntegrations(updated);
    state = state.copyWith(
        integrations: updated, successMessage: 'Integration updated.');
    _clearSuccessAfterDelay();
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────
  void clearMessages() {
    state = state.copyWith(clearSuccess: true, clearError: true);
  }

  void _clearSuccessAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) state = state.copyWith(clearSuccess: true);
    });
  }
}

// ─── Global Provider ─────────────────────────────────────────────────────────

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
