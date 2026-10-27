import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/transport/presentation/providers/transport_provider.dart';
import 'package:maya_flutter/portal/transport/data/models/transport_model.dart';
import 'package:maya_flutter/portal/transport/presentation/widgets/add_route_dialog.dart';

class TransportScreen extends ConsumerWidget {
  const TransportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, theme, isMobile),
                      const SizedBox(height: 24),
                      _buildSummaryCards(ref, theme, isMobile),
                      const SizedBox(height: 32),
                      _buildSearchAndFilters(ref, theme, isMobile),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: _buildRouteList(ref, theme, isMobile),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme, bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Transport',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                  'Manage school buses, routes, drivers, and student assignments.',
                  style:
                      theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
            ],
          ),
        ),
        if (!isMobile)
          ElevatedButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const AddRouteDialog(),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Route'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
      ],
    );
  }

  Widget _buildSummaryCards(WidgetRef ref, ThemeData theme, bool isMobile) {
    final routes = ref.watch(transportProvider).routes;
    if (routes.isEmpty) return const SizedBox();

    final totalRoutes = routes.length;
    final totalCapacity =
        routes.fold<int>(0, (sum, route) => sum + route.capacity);
    final totalStudents =
        routes.fold<int>(0, (sum, route) => sum + route.studentIds.length);
    final availableSeats = totalCapacity - totalStudents;

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _summaryCard('Active Routes', '$totalRoutes', Icons.directions_bus, AppTheme.primaryColor, theme, isMobile),
        _summaryCard('Total Capacity', '$totalCapacity', Icons.airline_seat_recline_normal, Colors.blue, theme, isMobile),
        _summaryCard('Assigned Students', '$totalStudents', Icons.people, Colors.green, theme, isMobile),
        _summaryCard('Available Seats', '$availableSeats', Icons.event_seat, Colors.orange, theme, isMobile),
      ],
    );
  }

  Widget _summaryCard(
      String title, String value, IconData icon, Color color, ThemeData theme, bool isMobile) {
    final width = isMobile ? 180.0 : 220.0;
    final isDark = theme.brightness == Brightness.dark;
    final displayIconColor = isDark ? Color.lerp(color, Colors.white, 0.4)! : color;
    final displayTint = isDark ? displayIconColor.withValues(alpha: 0.15) : color.withValues(alpha: 0.1);

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE5E7EB),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: displayTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: displayIconColor, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color ?? (isDark ? Colors.white : const Color(0xFF111827)),
                    letterSpacing: -0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(WidgetRef ref, ThemeData theme, bool isMobile) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: TextField(
              onChanged:
                  ref.read(transportFilterProvider.notifier).updateSearch,
              decoration: const InputDecoration(
                hintText: 'Search routes, buses, or drivers...',
                prefixIcon: Icon(Icons.search, color: Colors.grey),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRouteList(WidgetRef ref, ThemeData theme, bool isMobile) {
    final routes = ref.watch(filteredTransportProvider);
    final isLoading = ref.watch(transportProvider).isLoading;

    if (isLoading) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(32), child: CircularProgressIndicator()));
    }

    if (routes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(48),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(Icons.directions_bus_outlined,
                size: 64, color: theme.dividerColor),
            const SizedBox(height: 16),
            Text('No routes found',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Try adjusting your search query.',
                style:
                    theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          ],
        ),
      );
    }

    return isMobile
        ? ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: routes.length,
            itemBuilder: (context, index) =>
                _buildRouteCard(routes[index], theme),
          )
        : Wrap(
            spacing: 24,
            runSpacing: 24,
            children: routes
                .map((route) =>
                    SizedBox(width: 400, child: _buildRouteCard(route, theme)))
                .toList(),
          );
  }

  Widget _buildRouteCard(TransportRoute route, ThemeData theme) {
    final utilization =
        route.capacity > 0 ? (route.studentIds.length / route.capacity) : 0.0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(route.routeName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                  Text(route.id,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: Colors.grey)),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('Bus ${route.busNumber}',
                    style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Divider(height: 32),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(route.driverName,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(route.driverPhone,
                  style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Utilization',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text('${route.studentIds.length} / ${route.capacity}',
                  style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: utilization,
            backgroundColor: theme.dividerColor.withAlpha(25),
            color: utilization > 0.9
                ? Colors.red
                : (utilization > 0.7 ? Colors.orange : Colors.green),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 24),
          Text('Key Stops:',
              style: theme.textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: route.stops
                .map((stop) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(4),
                        border:
                            Border.all(color: theme.dividerColor.withAlpha(25)),
                      ),
                      child: Text(stop, style: const TextStyle(fontSize: 11)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {}, // Future: Route Details
              child: const Text('View Details'),
            ),
          )
        ],
      ),
    );
  }
}
