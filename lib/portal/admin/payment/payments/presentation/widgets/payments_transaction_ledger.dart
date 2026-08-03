import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/payment/payments/presentation/providers/payments_provider.dart';

class PaymentsTransactionLedger extends ConsumerWidget {
  const PaymentsTransactionLedger({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paymentsProvider);
    final theme = Theme.of(context);
    final transactions =
        ref.read(paymentsProvider.notifier).filteredTransactions;
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final dateFormat = DateFormat('MMM d, yyyy');

    if (state.isLoading && transactions.isEmpty) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }

    if (transactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(Icons.receipt_long,
                  size: 48, color: Colors.grey.withAlpha(100)),
              const SizedBox(height: 16),
              Text('No financial transactions found',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withAlpha(25)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    headingRowColor:
                        WidgetStateProperty.all(theme.colorScheme.surface),
                    showCheckboxColumn: false,
                    dataRowMaxHeight: 64,
                    dataRowMinHeight: 64,
                    columnSpacing: 24,
                    columns: const [
                      DataColumn(
                          label: Text('Invoice ID',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(
                          label: Text('Client/Student',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(
                          label: Text('Amount',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(
                          label: Text('Date',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(
                          label: Text('Method',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(
                          label: Text('Status',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('')),
                    ],
                    rows: transactions.map((tx) {
                      return DataRow(
                        onSelectChanged: (_) =>
                            context.push('/payments/${tx.id}'),
                        cells: [
                          DataCell(Text(tx.invoiceNumber,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'monospace'))),
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tx.parentName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                Text('For: ${tx.studentName}',
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                          DataCell(Text(currencyFormat.format(tx.amount),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold))),
                          DataCell(Text(dateFormat.format(tx.paymentDate))),
                          DataCell(Text(tx.paymentMethod)),
                          DataCell(_buildStatusChip(tx.status)),
                          DataCell(
                            IconButton(
                              icon: const Icon(Icons.more_vert),
                              onPressed: () {},
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'Paid':
        color = Colors.teal;
        break;
      case 'Pending':
        color = Colors.orange;
        break;
      case 'Overdue':
        color = Colors.red;
        break;
      case 'Refunded':
        color = Colors.purple;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 10,
            letterSpacing: 0.5),
      ),
    );
  }
}
