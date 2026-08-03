import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/service/communication/data/models/communication_model.dart';
import 'package:maya_flutter/portal/admin/service/communication/data/repositories/communications_repository.dart';

class CommunicationsState {
  final String? selectedConversationId;
  final String searchQuery;
  final String filterType; // All, Direct, Group, Announcement

  CommunicationsState({
    this.selectedConversationId,
    this.searchQuery = '',
    this.filterType = 'All',
  });

  CommunicationsState copyWith({
    String? selectedConversationId,
    String? searchQuery,
    String? filterType,
  }) {
    return CommunicationsState(
      selectedConversationId: selectedConversationId ?? this.selectedConversationId,
      searchQuery: searchQuery ?? this.searchQuery,
      filterType: filterType ?? this.filterType,
    );
  }
}

class CommunicationsNotifier extends StateNotifier<CommunicationsState> {
  final CommunicationsRepository _repo;

  CommunicationsNotifier(this._repo) : super(CommunicationsState()) {
    _repo.loadConversations();
  }

  void selectConversation(String id) {
    state = state.copyWith(selectedConversationId: id);
    _repo.markConversationAsRead(id);
  }

  void clearSelection() {
    state = state.copyWith(selectedConversationId: ''); // hack: can't set null easily in basic copyWith without extra boilerplate, so we use empty string for null
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilterType(String type) {
    state = state.copyWith(filterType: type);
  }

  Future<void> sendMessage(String text) async {
    final id = state.selectedConversationId;
    if (id == null || id.isEmpty) return;
    await _repo.sendMessage(id, text);
  }
}

final communicationsProvider = StateNotifierProvider<CommunicationsNotifier, CommunicationsState>((ref) {
  return CommunicationsNotifier(ref.watch(communicationsRepositoryProvider));
});

// Stream providers for the UI to consume real-time updates directly
final conversationsStreamProvider = StreamProvider.autoDispose<List<Conversation>>((ref) {
  final repo = ref.watch(communicationsRepositoryProvider);
  return repo.getConversationsStream().map((conversations) {
    final state = ref.watch(communicationsProvider);
    var filtered = conversations;
    
    if (state.filterType != 'All') {
      filtered = filtered.where((c) => c.type == state.filterType).toList();
    }
    
    if (state.searchQuery.isNotEmpty) {
      filtered = filtered.where((c) => c.name.toLowerCase().contains(state.searchQuery.toLowerCase())).toList();
    }
    
    return filtered;
  });
});

final currentMessagesStreamProvider = StreamProvider.autoDispose<List<Message>>((ref) {
  final repo = ref.watch(communicationsRepositoryProvider);
  final selectedId = ref.watch(communicationsProvider.select((s) => s.selectedConversationId));
  
  if (selectedId == null || selectedId.isEmpty) {
    return Stream.value([]);
  }
  
  return repo.getMessagesStream(selectedId);
});
