import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/facility/library/presentation/providers/library_provider.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/book_model.dart';

class BookDetailsScreen extends ConsumerWidget {
  final String bookId;

  const BookDetailsScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final booksAsync = ref.watch(libraryBooksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: booksAsync.when(
        data: (books) {
          final book = books.firstWhere(
            (b) => b.id == bookId,
            orElse: () => BookModel(
              id: '',
              isbn13: '',
              title: 'Not Found',
              author: '',
              publisher: '',
              publicationDate: '',
              categories: [],
              hasDigitalResource: false,
              subjects: [],
              edition: '',
              language: '',
              readingLevel: '',
              gradeLevel: '',
              callNumber: '',
              coverImageUrl: '',
            ),
          );

          if (book.id.isEmpty) {
            return const Center(child: Text('Book not found.'));
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 150,
                              height: 220,
                              decoration: BoxDecoration(
                                color:
                                    theme.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: theme.primaryColor
                                        .withValues(alpha: 0.3)),
                              ),
                              child: Icon(
                                book.hasDigitalResource
                                    ? Icons.tablet_mac
                                    : Icons.book,
                                size: 80,
                                color: theme.primaryColor,
                              ),
                            ),
                            const SizedBox(width: 32),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.title,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'by ${book.author}',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: book.categories
                                        .map((c) => Chip(label: Text(c)))
                                        .toList(),
                                  ),
                                  const SizedBox(height: 24),
                                  Row(
                                    children: [
                                      _buildInfoCol('ISBN', book.isbn13),
                                      const SizedBox(width: 32),
                                      _buildInfoCol(
                                          'Publisher', book.publisher),
                                      const SizedBox(width: 32),
                                      _buildInfoCol(
                                          'Year', book.publicationDate),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Copies & Status',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    _buildCopiesList(ref, book.id),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildInfoCol(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: valueColor)),
      ],
    );
  }

  Widget _buildCopiesList(WidgetRef ref, String bookId) {
    final copiesAsync = ref.watch(libraryCopiesProvider(bookId));

    return copiesAsync.when(
      data: (copies) {
        if (copies.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text('No copies tracked for this book.'),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: copies.length,
          itemBuilder: (context, index) {
            final copy = copies[index];
            final isOnLoan = copy.status == 'On Loan';
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blueGrey,
                  child: Icon(Icons.qr_code, color: Colors.white, size: 20),
                ),
                title: Text('Barcode: ${copy.barcode}'),
                subtitle: Text('Condition: ${copy.condition}'),
                trailing: Chip(
                  label: Text(copy.status),
                  backgroundColor:
                      isOnLoan ? Colors.orange.shade100 : Colors.green.shade100,
                  labelStyle: TextStyle(
                    color: isOnLoan
                        ? Colors.orange.shade900
                        : Colors.green.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Text('Error loading copies: $e'),
    );
  }
}
