import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/transport/transport_module/data/models/transport_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_transport_data.dart';

final transportRepositoryProvider = Provider<TransportRepository>((ref) {
  return TransportRepository();
});

class TransportRepository {
  TransportRepository();

  Future<List<TransportRoute>> getRoutes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? raw = prefs.getString('transport_routes');

      if (raw == null) {
        // Seed initial data
        await prefs.setString(
            'transport_routes', jsonEncode(mockTransportRoutes));
        raw = prefs.getString('transport_routes');
      }

      if (raw != null) {
        return (jsonDecode(raw) as List)
            .map((x) => TransportRoute.fromJson(x))
            .toList();
      }
      return [];
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<TransportRoute> createRoute(TransportRoute route) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final routes = await getRoutes();

      final newRoute = TransportRoute(
        id: 'TR-${DateTime.now().millisecondsSinceEpoch}',
        routeName: route.routeName,
        busNumber: route.busNumber,
        driverName: route.driverName,
        driverPhone: route.driverPhone,
        capacity: route.capacity,
        studentIds: route.studentIds,
        stops: route.stops,
      );

      routes.add(newRoute);
      await prefs.setString('transport_routes',
          jsonEncode(routes.map((r) => r.toJson()).toList()));

      return newRoute;
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> updateRoute(TransportRoute updatedRoute) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final routes = await getRoutes();

      final index = routes.indexWhere((r) => r.id == updatedRoute.id);
      if (index != -1) {
        routes[index] = updatedRoute;
        await prefs.setString('transport_routes',
            jsonEncode(routes.map((r) => r.toJson()).toList()));
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
