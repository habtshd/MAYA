import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class AcquisitionsScreen extends ConsumerStatefulWidget {
  const AcquisitionsScreen({super.key});

  @override
  ConsumerState<AcquisitionsScreen> createState() => _AcquisitionsScreenState();
}

class _AcquisitionsScreenState extends ConsumerState<AcquisitionsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Acquisitions & Ordering'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Purchase Requests',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('New Request'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: [
                  _buildRequestCard(
                    title: 'Advanced Physics 4th Edition',
                    requester: 'Mr. Davis (Science Dept)',
                    status: 'Pending Approval',
                    cost: '\$120.00',
                    color: Colors.orange,
                  ),
                  _buildRequestCard(
                    title: 'The Hate U Give (10 copies)',
                    requester: 'Ms. Smith (English Dept)',
                    status: 'Ordered',
                    cost: '\$150.00',
                    color: Colors.blue,
                  ),
                  _buildRequestCard(
                    title: 'World History Atlas',
                    requester: 'Mrs. Johnson (History Dept)',
                    status: 'Received',
                    cost: '\$85.00',
                    color: Colors.green,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(
      {required String title,
      required String requester,
      required String status,
      required String cost,
      required Color color}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(status,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('Requested by: $requester',
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            Text(cost,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
