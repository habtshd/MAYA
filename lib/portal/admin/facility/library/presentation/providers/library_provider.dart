import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/book_model.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/copy_model.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/repositories/library_repository.dart';

final libraryBooksProvider = FutureProvider<List<BookModel>>((ref) async {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.getBooks();
});

final libraryCopiesProvider =
    FutureProvider.family<List<CopyModel>, String>((ref, bookId) async {
  final repo = ref.watch(libraryRepositoryProvider);
  return repo.getBookCopies(bookId);
});

class LibraryNotifier extends StateNotifier<AsyncValue<void>> {
  final LibraryRepository _repository;
  final Ref _ref;

  LibraryNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> createBook(BookModel book) async {
    state = const AsyncValue.loading();
    try {
      await _repository.createBook(book);
      _ref.invalidate(libraryBooksProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final libraryActionProvider =
    StateNotifierProvider<LibraryNotifier, AsyncValue<void>>((ref) {
  return LibraryNotifier(ref.watch(libraryRepositoryProvider), ref);
});
