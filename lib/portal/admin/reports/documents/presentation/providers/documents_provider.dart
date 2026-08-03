import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/reports/documents/data/models/document_model.dart';
import 'package:maya_flutter/portal/admin/reports/documents/data/repositories/documents_repository.dart';

class DocumentsState {
  final bool isLoading;
  final List<DocumentModel> documents;
  final String categoryFilter;
  final String typeFilter;
  final String searchQuery;
  final String sortBy; // 'name', 'date', 'size', 'owner'
  final bool showArchived;
  final String? error;
  final bool isUploading;

  const DocumentsState({
    this.isLoading = false,
    this.documents = const [],
    this.categoryFilter = 'All Documents',
    this.typeFilter = 'All Types',
    this.searchQuery = '',
    this.sortBy = 'date',
    this.showArchived = false,
    this.error,
    this.isUploading = false,
  });

  DocumentsState copyWith({
    bool? isLoading,
    List<DocumentModel>? documents,
    String? categoryFilter,
    String? typeFilter,
    String? searchQuery,
    String? sortBy,
    bool? showArchived,
    String? error,
    bool? isUploading,
  }) {
    return DocumentsState(
      isLoading: isLoading ?? this.isLoading,
      documents: documents ?? this.documents,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      typeFilter: typeFilter ?? this.typeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      showArchived: showArchived ?? this.showArchived,
      error: error,
      isUploading: isUploading ?? this.isUploading,
    );
  }
}

class DocumentsNotifier extends StateNotifier<DocumentsState> {
  final DocumentsRepository _repo;

  DocumentsNotifier(this._repo) : super(const DocumentsState()) {
    fetchDocuments();
  }

  Future<void> fetchDocuments() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final docs = await _repo.getDocuments(
        category: state.categoryFilter,
        includeArchived: state.showArchived,
      );
      state = state.copyWith(isLoading: false, documents: docs);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setCategoryFilter(String cat) {
    state = state.copyWith(categoryFilter: cat);
    fetchDocuments();
  }

  void setTypeFilter(String type) {
    state = state.copyWith(typeFilter: type);
  }

  void setSearchQuery(String q) {
    state = state.copyWith(searchQuery: q);
  }

  void setSortBy(String sort) {
    state = state.copyWith(sortBy: sort);
  }

  void toggleArchived() {
    state = state.copyWith(showArchived: !state.showArchived);
    fetchDocuments();
  }

  Future<void> simulateUpload({
    required String name,
    required String category,
    required int fileSizeBytes,
    required String mimeType,
  }) async {
    state = state.copyWith(isUploading: true, error: null);
    try {
      final doc = await _repo.uploadDocument(
        name: name,
        category: category,
        studentId: '',
        mimeType: mimeType,
        fileSizeBytes: fileSizeBytes,
      );
      final updated = [doc, ...state.documents];
      state = state.copyWith(isUploading: false, documents: updated);
    } catch (e) {
      state = state.copyWith(isUploading: false, error: 'Upload failed');
    }
  }

  Future<void> deleteDocument(String id) async {
    final prev = state.documents;
    state = state.copyWith(
      documents: prev.where((d) => d.id != id).toList(),
      error: null,
    );
    try {
      await _repo.deleteDocument(id);
    } catch (e) {
      state = state.copyWith(documents: prev, error: 'Delete failed');
    }
  }

  Future<void> archiveDocument(String id) async {
    final prev = state.documents;
    final updated = prev.map((d) => d.id == id ? d.copyWith(isArchived: true) : d).toList();
    state = state.copyWith(documents: updated, error: null);
    try {
      await _repo.archiveDocument(id);
    } catch (e) {
      state = state.copyWith(documents: prev, error: 'Archive failed');
    }
  }

  List<DocumentModel> get filteredDocuments {
    var list = state.documents;

    if (state.categoryFilter == 'Archived Documents') {
      list = list.where((d) => d.isArchived).toList();
    } else if (state.categoryFilter != 'All Documents') {
      list = list.where((d) => d.category == state.categoryFilter && !d.isArchived).toList();
    } else if (!state.showArchived) {
      list = list.where((d) => !d.isArchived).toList();
    }

    if (state.typeFilter != 'All Types') {
      list = list.where((d) {
        if (state.typeFilter == 'PDF') return d.mimeType.contains('pdf');
        if (state.typeFilter == 'Image') return d.mimeType.contains('image');
        if (state.typeFilter == 'Word') return d.mimeType.contains('word') || d.mimeType.contains('docx');
        return true;
      }).toList();
    }

    if (state.searchQuery.isNotEmpty) {
      final q = state.searchQuery.toLowerCase();
      list = list.where((d) =>
        d.name.toLowerCase().contains(q) ||
        d.studentName.toLowerCase().contains(q) ||
        d.owner.toLowerCase().contains(q) ||
        d.category.toLowerCase().contains(q)
      ).toList();
    }

    // Sort
    switch (state.sortBy) {
      case 'name':
        list.sort((a, b) => a.name.compareTo(b.name));
      case 'size':
        list.sort((a, b) => b.fileSizeBytes.compareTo(a.fileSizeBytes));
      case 'owner':
        list.sort((a, b) => a.owner.compareTo(b.owner));
      default: // 'date'
        list.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    }

    return list;
  }
}

final documentsProvider = StateNotifierProvider<DocumentsNotifier, DocumentsState>((ref) {
  return DocumentsNotifier(ref.watch(documentsRepositoryProvider));
});
