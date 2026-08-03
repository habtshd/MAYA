import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/payment/payments/data/models/payment_model.dart';
import 'package:maya_flutter/portal/admin/payment/payments/data/repositories/payments_repository.dart';

class PaymentsState {
  final bool isLoading;
  final List<PaymentTransaction> transactions;
  final PaymentSummary? summary;
  final PaymentAnalytics? analytics;
  final String statusFilter;
  final String methodFilter;
  final String searchQuery;
  final String? error;

  PaymentsState({
    this.isLoading = false,
    this.transactions = const [],
    this.summary,
    this.analytics,
    this.statusFilter = 'All Statuses',
    this.methodFilter = 'All Methods',
    this.searchQuery = '',
    this.error,
  });

  PaymentsState copyWith({
    bool? isLoading,
    List<PaymentTransaction>? transactions,
    PaymentSummary? summary,
    PaymentAnalytics? analytics,
    String? statusFilter,
    String? methodFilter,
    String? searchQuery,
    String? error,
  }) {
    return PaymentsState(
      isLoading: isLoading ?? this.isLoading,
      transactions: transactions ?? this.transactions,
      summary: summary ?? this.summary,
      analytics: analytics ?? this.analytics,
      statusFilter: statusFilter ?? this.statusFilter,
      methodFilter: methodFilter ?? this.methodFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      error: error,
    );
  }
}

class PaymentsNotifier extends StateNotifier<PaymentsState> {
  final PaymentsRepository _repo;

  PaymentsNotifier(this._repo) : super(PaymentsState()) {
    fetchData();
  }

  Future<void> fetchData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final transactions = await _repo.getTransactions(
        statusFilter: state.statusFilter,
        methodFilter: state.methodFilter,
      );
      final summary = await _repo.getSummary();
      final analytics = await _repo.getAnalytics();

      state = state.copyWith(
        isLoading: false,
        transactions: transactions,
        summary: summary,
        analytics: analytics,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setStatusFilter(String filter) {
    state = state.copyWith(statusFilter: filter);
    fetchData();
  }

  void setMethodFilter(String filter) {
    state = state.copyWith(methodFilter: filter);
    fetchData();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> markAsPaid(String id, String method) async {
    final index = state.transactions.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final oldTransactions = List<PaymentTransaction>.from(state.transactions);
    final optimisticTransaction = oldTransactions[index].copyWith(
        status: 'Paid', paymentMethod: method, paymentDate: DateTime.now());

    final newTransactions = List<PaymentTransaction>.from(state.transactions)
      ..[index] = optimisticTransaction;
    state = state.copyWith(transactions: newTransactions);

    try {
      await _repo.updatePaymentStatus(id, 'Paid', method);
      final newSummary = await _repo.getSummary();
      state = state.copyWith(summary: newSummary);
    } catch (e) {
      state = state.copyWith(
          transactions: oldTransactions,
          error: 'Failed to update payment status');
    }
  }

  Future<void> createInvoice(PaymentTransaction transaction) async {
    try {
      final created = await _repo.createInvoice(transaction);
      final newTransactions = [created, ...state.transactions];
      final newSummary = await _repo.getSummary();
      state =
          state.copyWith(transactions: newTransactions, summary: newSummary);
    } catch (e) {
      state = state.copyWith(error: 'Failed to create invoice');
    }
  }

  List<PaymentTransaction> get filteredTransactions {
    if (state.searchQuery.isEmpty) return state.transactions;
    return state.transactions.where((t) {
      return t.studentName
              .toLowerCase()
              .contains(state.searchQuery.toLowerCase()) ||
          t.invoiceNumber
              .toLowerCase()
              .contains(state.searchQuery.toLowerCase()) ||
          t.parentName.toLowerCase().contains(state.searchQuery.toLowerCase());
    }).toList();
  }
}

final paymentsProvider =
    StateNotifierProvider<PaymentsNotifier, PaymentsState>((ref) {
  return PaymentsNotifier(ref.watch(paymentsRepositoryProvider));
});
