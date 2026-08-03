import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/book_model.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/copy_model.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/loan_model.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/fine_model.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/reservation_model.dart';
import 'package:maya_flutter/core/network/library_mock_data.dart';
import 'package:maya_flutter/core/error/failure.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  return LibraryRepository();
});

class LibraryRepository {
  LibraryRepository();

  Future<List<Map<String, dynamic>>> _getRawData(
      String key, List<Map<String, dynamic>> mockSeed) async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString(key);
    if (raw == null) {
      await prefs.setString(key, jsonEncode(mockSeed));
      raw = prefs.getString(key);
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawData(String key, List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  Future<List<BookModel>> getBooks() async {
    try {
      final data = await _getRawData('library_books', mockLibraryBooks);
      return data.map((e) => BookModel.fromJson(e)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> createBook(BookModel book) async {
    try {
      final data = await _getRawData('library_books', mockLibraryBooks);
      data.add(book.toJson());
      await _saveRawData('library_books', data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<BookModel> getBookDetails(String id) async {
    try {
      final data = await _getRawData('library_books', mockLibraryBooks);
      final book = data.firstWhere((b) => b['id'] == id,
          orElse: () => throw const Failure(message: 'Book not found'));
      return BookModel.fromJson(book);
    } catch (e) {
      if (e is Failure) rethrow;
      throw Failure(message: e.toString());
    }
  }

  Future<List<CopyModel>> getBookCopies(String bookId) async {
    try {
      final data = await _getRawData('library_copies', mockLibraryCopies);
      return data
          .where((c) => c['bookId'] == bookId)
          .map((e) => CopyModel.fromJson(e))
          .toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<LoanModel>> getActiveLoans(String memberId) async {
    try {
      final data = await _getRawData('library_loans', mockLibraryLoans);
      return data
          .where((l) =>
              l['memberId'] == memberId &&
              (l['status'] == 'Active' || l['status'] == 'Overdue'))
          .map((e) => LoanModel.fromJson(e))
          .toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<LoanModel> checkoutCopy(String copyId, String memberId) async {
    try {
      final loans = await _getRawData('library_loans', mockLibraryLoans);
      final copies = await _getRawData('library_copies', mockLibraryCopies);

      final copyIndex = copies.indexWhere((c) => c['id'] == copyId);
      if (copyIndex == -1 || copies[copyIndex]['status'] != 'Available') {
        throw const Failure(message: 'Copy not available for checkout');
      }

      copies[copyIndex]['status'] = 'On Loan';
      await _saveRawData('library_copies', copies);

      final newLoan = {
        'id': 'LOAN-${DateTime.now().millisecondsSinceEpoch}',
        'copyId': copyId,
        'bookId': copies[copyIndex]['bookId'],
        'memberId': memberId,
        'checkoutDate': DateTime.now().toIso8601String(),
        'dueDate':
            DateTime.now().add(const Duration(days: 14)).toIso8601String(),
        'returnDate': null,
        'renewals': 0,
        'status': 'Active',
      };

      loans.add(newLoan);
      await _saveRawData('library_loans', loans);

      return LoanModel.fromJson(newLoan);
    } catch (e) {
      if (e is Failure) rethrow;
      throw Failure(message: e.toString());
    }
  }

  Future<LoanModel> returnCopy(String copyId) async {
    try {
      final loans = await _getRawData('library_loans', mockLibraryLoans);
      final copies = await _getRawData('library_copies', mockLibraryCopies);

      final copyIndex = copies.indexWhere((c) => c['id'] == copyId);
      if (copyIndex != -1) {
        copies[copyIndex]['status'] = 'Available';
        await _saveRawData('library_copies', copies);
      }

      final loanIndex = loans.indexWhere(
          (l) => l['copyId'] == copyId && l['status'] != 'Returned');
      if (loanIndex != -1) {
        loans[loanIndex]['status'] = 'Returned';
        loans[loanIndex]['returnDate'] = DateTime.now().toIso8601String();
        await _saveRawData('library_loans', loans);
        return LoanModel.fromJson(loans[loanIndex]);
      }

      throw const Failure(message: 'Active loan not found for this copy');
    } catch (e) {
      if (e is Failure) rethrow;
      throw Failure(message: e.toString());
    }
  }

  Future<List<ReservationModel>> getActiveReservations(String memberId) async {
    try {
      final data =
          await _getRawData('library_reservations', mockLibraryReservations);
      return data
          .where((r) =>
              r['memberId'] == memberId &&
              r['status'] != 'Fulfilled' &&
              r['status'] != 'Cancelled')
          .map((e) => ReservationModel.fromJson(e))
          .toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<FineModel>> getMemberFines(String memberId) async {
    try {
      final data = await _getRawData('library_fines', mockLibraryFines);
      return data
          .where((f) => f['memberId'] == memberId)
          .map((e) => FineModel.fromJson(e))
          .toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<ReservationModel> reserveBook(String bookId, String memberId) async {
    try {
      final reservations =
          await _getRawData('library_reservations', mockLibraryReservations);

      final newReservation = {
        'id': 'RES-${DateTime.now().millisecondsSinceEpoch}',
        'bookId': bookId,
        'memberId': memberId,
        'requestDate': DateTime.now().toIso8601String(),
        'status': 'Pending',
        'availableUntil': null,
        'queuePosition': reservations
                .where((r) => r['bookId'] == bookId && r['status'] == 'Pending')
                .length +
            1,
      };

      reservations.add(newReservation);
      await _saveRawData('library_reservations', reservations);

      return ReservationModel.fromJson(newReservation);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
