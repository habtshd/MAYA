import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/facility/library/presentation/providers/library_provider.dart';

class LibraryDashboardScreen extends ConsumerWidget {
  const LibraryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final booksAsync = ref.watch(libraryBooksProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Library Command Center'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: booksAsync.when(
        data: (books) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Library Overview',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => context.go('/library/catalog'),
                          icon: const Icon(Icons.search),
                          label: const Text('Search Catalog'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.primaryColor,
                            side:
                                const BorderSide(color: AppTheme.primaryColor),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => context.go('/library/circulation'),
                          icon: const Icon(Icons.compare_arrows),
                          label: const Text('Circulation Desk'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => context.go('/library/inventory'),
                          icon: const Icon(Icons.qr_code_scanner),
                          label: const Text('Inventory'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => context.go('/library/acquisitions'),
                          icon: const Icon(Icons.shopping_cart_checkout),
                          label: const Text('Acquisitions'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        _buildStatCard(
                          context,
                          title: 'Total Titles',
                          value: books.length.toString(),
                          icon: Icons.menu_book,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 16),
                        _buildStatCard(
                          context,
                          title: 'Active Loans',
                          value: '1', // Placeholder for now
                          icon: Icons.assignment_return,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 16),
                        _buildStatCard(
                          context,
                          title: 'Digital Resources',
                          value: books
                              .where((b) => b.hasDigitalResource)
                              .length
                              .toString(),
                          icon: Icons.tablet_mac,
                          color: Colors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    DefaultTabController(
                      length: 3,
                      child: Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TabBar(
                              indicatorColor: Colors.amberAccent,
                              labelColor: Colors.amberAccent,
                              unselectedLabelColor: Colors.grey.shade400,
                              indicatorSize: TabBarIndicatorSize.label,
                              dividerColor: Colors.transparent,
                              labelPadding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 8),
                              isScrollable: true,
                              tabs: const [
                                Tab(text: 'All Books'),
                                Tab(text: 'Physical Books'),
                                Tab(text: 'eBooks & Digital'),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: TabBarView(
                                children: [
                                  _buildBookList(books),
                                  _buildBookList(books
                                      .where((b) => !b.hasDigitalResource)
                                      .toList()),
                                  _buildBookList(books
                                      .where((b) => b.hasDigitalResource)
                                      .toList()),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.go('/library/add');
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Book'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildBookList(List books) {
    if (books.isEmpty) {
      return const Center(child: Text('No books found in this category.'));
    }
    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: book.hasDigitalResource
                  ? Colors.green
                  : AppTheme.primaryColor,
              child: Icon(
                  book.hasDigitalResource ? Icons.tablet_mac : Icons.book,
                  color: Colors.white),
            ),
            title: Text(book.title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${book.author} • ${book.categories.join(', ')}'),
            trailing: IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              onPressed: () {
                context.go('/library/book/${book.id}');
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(BuildContext context,
      {required String title,
      required String value,
      required IconData icon,
      required Color color}) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(title,
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
