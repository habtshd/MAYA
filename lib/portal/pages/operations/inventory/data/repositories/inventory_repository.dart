import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/portal/pages/operations/inventory/data/models/asset_model.dart';
import 'package:maya_flutter/portal/pages/operations/inventory/data/models/maintenance_model.dart';
import 'package:maya_flutter/core/network/mock_inventory_data.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepository();
});

class InventoryRepository {
  InventoryRepository();

  Future<List<Map<String, dynamic>>> _getRawData(String key, List<Map<String, dynamic>> mockSeed) async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString(key);
    if (raw == null) {
      await prefs.setString(key, jsonEncode(mockSeed));
      raw = prefs.getString(key);
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawData(String key, List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  Future<List<AssetModel>> getAssets() async {
    try {
      final data = await _getRawData('inventory_assets', mockAssets);
      return data.map((e) => AssetModel.fromJson(e)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<AssetModel> createAsset(AssetModel asset) async {
    try {
      final data = await _getRawData('inventory_assets', mockAssets);
      
      final newAsset = asset.toJson();
      newAsset['id'] = 'AST-${DateTime.now().millisecondsSinceEpoch}';
      
      data.add(newAsset);
      await _saveRawData('inventory_assets', data);
      
      return AssetModel.fromJson(newAsset);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> updateAssetStatus(String id, String status) async {
    try {
      final data = await _getRawData('inventory_assets', mockAssets);
      final index = data.indexWhere((a) => a['id'] == id);
      if (index != -1) {
        data[index]['status'] = status;
        await _saveRawData('inventory_assets', data);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<MaintenanceModel>> getMaintenanceRecords() async {
    try {
      final data = await _getRawData('inventory_maintenance', mockMaintenanceRecords);
      return data.map((e) => MaintenanceModel.fromJson(e)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<MaintenanceModel> createMaintenanceRecord(MaintenanceModel record) async {
    try {
      final data = await _getRawData('inventory_maintenance', mockMaintenanceRecords);
      
      final newRecord = record.toJson();
      newRecord['id'] = 'MNT-${DateTime.now().millisecondsSinceEpoch}';
      newRecord['status'] = 'Scheduled';
      
      data.add(newRecord);
      await _saveRawData('inventory_maintenance', data);
      
      return MaintenanceModel.fromJson(newRecord);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
