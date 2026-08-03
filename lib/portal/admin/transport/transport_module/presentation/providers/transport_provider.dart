import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/transport/transport_module/data/models/transport_model.dart';
import 'package:maya_flutter/portal/admin/transport/transport_module/data/repositories/transport_repository.dart';

class TransportState {
  final bool isLoading;
  final List<TransportRoute> routes;
  final String? error;

  TransportState({this.isLoading = false, this.routes = const [], this.error});

  TransportState copyWith(
      {bool? isLoading, List<TransportRoute>? routes, String? error}) {
    return TransportState(
      isLoading: isLoading ?? this.isLoading,
      routes: routes ?? this.routes,
      error: error,
    );
  }
}

class TransportNotifier extends StateNotifier<TransportState> {
  final TransportRepository _repo;

  TransportNotifier(this._repo) : super(TransportState()) {
    fetchRoutes();
  }

  Future<void> fetchRoutes() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.getRoutes();
      state = state.copyWith(isLoading: false, routes: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<TransportRoute?> addRoute(TransportRoute route) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final newRoute = await _repo.createRoute(route);
      state = state.copyWith(
        isLoading: false,
        routes: [...state.routes, newRoute],
      );
      return newRoute;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }
}

final transportProvider =
    StateNotifierProvider<TransportNotifier, TransportState>((ref) {
  return TransportNotifier(ref.watch(transportRepositoryProvider));
});

// Search and filter state
class TransportFilterState {
  final String searchQuery;

  TransportFilterState({this.searchQuery = ''});

  TransportFilterState copyWith({String? searchQuery}) {
    return TransportFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class TransportFilterNotifier extends StateNotifier<TransportFilterState> {
  TransportFilterNotifier() : super(TransportFilterState());

  void updateSearch(String query) => state = state.copyWith(searchQuery: query);
}

final transportFilterProvider =
    StateNotifierProvider<TransportFilterNotifier, TransportFilterState>((ref) {
  return TransportFilterNotifier();
});

final filteredTransportProvider = Provider<List<TransportRoute>>((ref) {
  final transportState = ref.watch(transportProvider);
  final filter = ref.watch(transportFilterProvider);

  if (filter.searchQuery.isEmpty) {
    return transportState.routes;
  }

  final query = filter.searchQuery.toLowerCase();
  return transportState.routes.where((route) {
    return route.routeName.toLowerCase().contains(query) ||
        route.driverName.toLowerCase().contains(query) ||
        route.busNumber.toLowerCase().contains(query);
  }).toList();
});
