import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/operations/inventory/data/models/asset_model.dart';
import 'package:maya_flutter/portal/admin/operations/inventory/data/models/maintenance_model.dart';
import 'package:maya_flutter/portal/admin/operations/inventory/data/repositories/inventory_repository.dart';

// ── Assets ─────────────────────────────────────────────────────────────────
class InventoryState {
  final bool isLoading;
  final List<AssetModel> assets;
  final String? error;

  InventoryState({this.isLoading = false, this.assets = const [], this.error});

  InventoryState copyWith(
          {bool? isLoading, List<AssetModel>? assets, String? error}) =>
      InventoryState(
        isLoading: isLoading ?? this.isLoading,
        assets: assets ?? this.assets,
        error: error,
      );
}

class InventoryNotifier extends StateNotifier<InventoryState> {
  final InventoryRepository _repo;

  InventoryNotifier(this._repo) : super(InventoryState()) {
    fetchAssets();
  }

  Future<void> fetchAssets() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.getAssets();
      state = state.copyWith(isLoading: false, assets: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> addAsset(AssetModel asset) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final newAsset = await _repo.createAsset(asset);
      state =
          state.copyWith(isLoading: false, assets: [...state.assets, newAsset]);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      await _repo.updateAssetStatus(id, status);
      final updated = state.assets
          .map((a) => a.id == id
              ? AssetModel(
                  id: a.id,
                  name: a.name,
                  category: a.category,
                  location: a.location,
                  assignedTo: a.assignedTo,
                  status: status,
                  purchaseDate: a.purchaseDate,
                  purchasePrice: a.purchasePrice,
                  serialNumber: a.serialNumber,
                  condition: a.condition,
                )
              : a)
          .toList();
      state = state.copyWith(assets: updated);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final inventoryProvider =
    StateNotifierProvider<InventoryNotifier, InventoryState>(
        (ref) => InventoryNotifier(ref.watch(inventoryRepositoryProvider)));

// Search filter
final inventorySearchProvider = StateProvider<String>((ref) => '');
final inventoryCategoryFilterProvider = StateProvider<String?>((ref) => null);

final filteredAssetsProvider = Provider<List<AssetModel>>((ref) {
  final assets = ref.watch(inventoryProvider).assets;
  final search = ref.watch(inventorySearchProvider).toLowerCase();
  final category = ref.watch(inventoryCategoryFilterProvider);

  return assets.where((a) {
    final matchesSearch = search.isEmpty ||
        a.name.toLowerCase().contains(search) ||
        a.location.toLowerCase().contains(search) ||
        a.serialNumber.toLowerCase().contains(search);
    final matchesCategory = category == null || a.category == category;
    return matchesSearch && matchesCategory;
  }).toList();
});

// ── Maintenance ─────────────────────────────────────────────────────────────
class MaintenanceNotifier
    extends StateNotifier<AsyncValue<List<MaintenanceModel>>> {
  final InventoryRepository _repo;

  MaintenanceNotifier(this._repo) : super(const AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = const AsyncValue.loading();
    try {
      final data = await _repo.getMaintenanceRecords();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addRecord(MaintenanceModel record) async {
    try {
      final newRecord = await _repo.createMaintenanceRecord(record);
      final current = state.value ?? [];
      state = AsyncValue.data([newRecord, ...current]);
    } catch (e) {
      rethrow;
    }
  }
}

final maintenanceProvider = StateNotifierProvider<MaintenanceNotifier,
        AsyncValue<List<MaintenanceModel>>>(
    (ref) => MaintenanceNotifier(ref.watch(inventoryRepositoryProvider)));
