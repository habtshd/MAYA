import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/operations/inventory/presentation/providers/inventory_provider.dart';
import 'package:maya_flutter/portal/admin/operations/inventory/data/models/asset_model.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  static const _categories = [
    'Electronics',
    'Furniture',
    'Sports',
    'Lab Equipment',
    'Other'
  ];

  static const _statusColors = {
    'Active': Colors.green,
    'Under Maintenance': Colors.orange,
    'Disposed': Colors.red,
    'Lost': Colors.purple,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;
    final inventoryState = ref.watch(inventoryProvider);
    final filtered = ref.watch(filteredAssetsProvider);
    final categoryFilter = ref.watch(inventoryCategoryFilterProvider);

    final totalAssets = inventoryState.assets.length;
    final activeCount =
        inventoryState.assets.where((a) => a.status == 'Active').length;
    final maintenanceCount = inventoryState.assets
        .where((a) => a.status == 'Under Maintenance')
        .length;
    final totalValue =
        inventoryState.assets.fold(0.0, (sum, a) => sum + a.purchasePrice);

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
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Inventory & Assets',
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                            fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(
                                    'Track school assets, equipment, and maintenance schedules.',
                                    style: theme.textTheme.bodyMedium
                                        ?.copyWith(color: Colors.grey)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              if (!isMobile)
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      context.go('/inventory/maintenance'),
                                  icon: const Icon(Icons.build_outlined,
                                      size: 18),
                                  label: const Text('Maintenance'),
                                ),
                              const SizedBox(width: 12),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    _showAddAssetDialog(context, ref),
                                icon: const Icon(Icons.add),
                                label: const Text('Add Asset'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Summary Cards
                      if (!inventoryState.isLoading) ...[
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _summaryCard(
                                'Total Assets',
                                '$totalAssets',
                                Icons.inventory_2_outlined,
                                Colors.blue,
                                theme,
                                isMobile),
                            _summaryCard(
                                'Active',
                                '$activeCount',
                                Icons.check_circle_outline,
                                Colors.green,
                                theme,
                                isMobile),
                            _summaryCard(
                                'Under Maintenance',
                                '$maintenanceCount',
                                Icons.build_circle_outlined,
                                Colors.orange,
                                theme,
                                isMobile),
                            _summaryCard(
                                'Total Value',
                                '\$${totalValue.toStringAsFixed(0)}',
                                Icons.attach_money_outlined,
                                AppTheme.primaryColor,
                                theme,
                                isMobile),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Search & Filter Row
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: theme.dividerColor.withAlpha(25)),
                              ),
                              child: TextField(
                                onChanged: (v) => ref
                                    .read(inventorySearchProvider.notifier)
                                    .state = v,
                                decoration: const InputDecoration(
                                  hintText:
                                      'Search by name, location, serial number…',
                                  prefixIcon:
                                      Icon(Icons.search, color: Colors.grey),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (!isMobile)
                            DropdownButton<String?>(
                              value: categoryFilter,
                              hint: const Text('All Categories'),
                              underline: const SizedBox(),
                              items: [
                                const DropdownMenuItem(
                                    value: null, child: Text('All Categories')),
                                ..._categories.map((c) =>
                                    DropdownMenuItem(value: c, child: Text(c))),
                              ],
                              onChanged: (val) => ref
                                  .read(
                                      inventoryCategoryFilterProvider.notifier)
                                  .state = val,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Asset Grid / List
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: inventoryState.isLoading
                      ? const Center(
                          child: Padding(
                              padding: EdgeInsets.all(48),
                              child: CircularProgressIndicator()))
                      : filtered.isEmpty
                          ? _emptyState(theme)
                          : isMobile
                              ? Column(
                                  children: filtered
                                      .map((a) => _assetCard(a, theme, ref))
                                      .toList())
                              : Wrap(
                                  spacing: 20,
                                  runSpacing: 20,
                                  children: filtered
                                      .map((a) => SizedBox(
                                          width: 360,
                                          child: _assetCard(a, theme, ref)))
                                      .toList(),
                                ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 48)),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color,
      ThemeData theme, bool isMobile) {
    return Container(
      width: isMobile ? 150.0 : 200.0,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(value,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title,
              style: theme.textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _assetCard(AssetModel asset, ThemeData theme, WidgetRef ref) {
    final statusColor = _statusColors[asset.status] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.all(20),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(asset.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(asset.category,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: Colors.grey)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(asset.status,
                    style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Divider(height: 24),
          _infoRow(Icons.location_on_outlined, asset.location, theme),
          const SizedBox(height: 6),
          _infoRow(Icons.fingerprint_outlined, asset.serialNumber, theme),
          const SizedBox(height: 6),
          _infoRow(Icons.star_outline_rounded, asset.condition, theme),
          const SizedBox(height: 6),
          _infoRow(Icons.attach_money_outlined,
              '\$${asset.purchasePrice.toStringAsFixed(2)}', theme),
          if (asset.status == 'Active') ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => ref
                    .read(inventoryProvider.notifier)
                    .updateStatus(asset.id, 'Under Maintenance'),
                icon: const Icon(Icons.build_outlined, size: 16),
                label: const Text('Flag for Maintenance'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
            child: Text(text,
                style: theme.textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w500))),
      ],
    );
  }

  Widget _emptyState(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: theme.dividerColor),
          const SizedBox(height: 16),
          Text('No assets found',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Try adjusting your search or add a new asset.',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
        ],
      ),
    );
  }

  void _showAddAssetDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final serialCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '0');
    String category = 'Electronics';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Asset'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                      controller: nameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Asset Name')),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) => setState(() => category = val!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                      controller: locationCtrl,
                      decoration: const InputDecoration(labelText: 'Location')),
                  const SizedBox(height: 12),
                  TextField(
                      controller: serialCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Serial Number')),
                  const SizedBox(height: 12),
                  TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Purchase Price (\$)')),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final asset = AssetModel(
                  id: '',
                  name: nameCtrl.text,
                  category: category,
                  location: locationCtrl.text,
                  assignedTo: '',
                  status: 'Active',
                  purchaseDate:
                      DateTime.now().toIso8601String().split('T').first,
                  purchasePrice: double.tryParse(priceCtrl.text) ?? 0,
                  serialNumber: serialCtrl.text,
                  condition: 'Excellent',
                );
                await ref.read(inventoryProvider.notifier).addAsset(asset);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
