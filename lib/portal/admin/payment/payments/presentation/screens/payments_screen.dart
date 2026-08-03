import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/payment/payments/presentation/widgets/payments_financial_header.dart';
import 'package:maya_flutter/portal/admin/payment/payments/presentation/widgets/payments_revenue_dashboard.dart';
import 'package:maya_flutter/portal/admin/payment/payments/presentation/widgets/payments_transaction_ledger.dart';

class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width <
        1024; // Use tablet breakpoint for side-by-side

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PaymentsFinancialHeader(isMobile: isMobile),
              const SizedBox(height: 24),
              Expanded(
                child: isMobile
                    ? CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                              child:
                                  PaymentsRevenueDashboard(isMobile: isMobile)),
                          const SliverToBoxAdapter(child: SizedBox(height: 24)),
                          SliverToBoxAdapter(
                              child: PaymentsTransactionLedger(
                                  isMobile: isMobile)),
                        ],
                      )
                    : const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: SingleChildScrollView(
                              child: PaymentsTransactionLedger(isMobile: false),
                            ),
                          ),
                          SizedBox(width: 24),
                          Expanded(
                            flex: 4,
                            child: SingleChildScrollView(
                              child: PaymentsRevenueDashboard(isMobile: false),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
