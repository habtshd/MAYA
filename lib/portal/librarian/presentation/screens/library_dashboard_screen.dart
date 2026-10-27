import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/librarian/presentation/providers/library_provider.dart';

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
    final isDark = theme.brightness == Brightness.dark;
    final displayIconColor = isDark ? Color.lerp(color, Colors.white, 0.4)! : color;
    final displayTint = isDark ? displayIconColor.withValues(alpha: 0.15) : color.withValues(alpha: 0.1);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE5E7EB),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: displayTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: displayIconColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.titleLarge?.color ?? (isDark ? Colors.white : const Color(0xFF111827)),
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
