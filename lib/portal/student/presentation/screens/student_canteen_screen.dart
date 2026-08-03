import 'package:flutter/material.dart';

class StudentCanteenScreen extends StatelessWidget {
  const StudentCanteenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final menuItems = [
      {
        'name': 'Grilled Chicken Salad',
        'price': '\$5.50',
        'category': 'Lunch',
        'tags': ['Healthy', 'High Protein'],
        'icon': Icons.set_meal,
        'color': Colors.green,
      },
      {
        'name': 'Vegan Wrap',
        'price': '\$4.00',
        'category': 'Lunch',
        'tags': ['Vegan'],
        'icon': Icons.eco,
        'color': Colors.lightGreen,
      },
      {
        'name': 'Fruit Parfait',
        'price': '\$3.50',
        'category': 'Breakfast',
        'tags': ['Vegetarian', 'Sweet'],
        'icon': Icons.icecream,
        'color': Colors.pink,
      },
      {
        'name': 'Beef Burger & Fries',
        'price': '\$6.50',
        'category': 'Lunch',
        'tags': ['Halal'],
        'icon': Icons.fastfood,
        'color': Colors.orange,
      },
    ];

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Canteen Menu'),
          backgroundColor: theme.cardColor,
          elevation: 0,
          bottom: TabBar(
            labelColor: const Color(0xFFDB8750),
            unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            indicatorColor: const Color(0xFFDB8750),
            tabs: const [
              Tab(text: 'Breakfast'),
              Tab(text: 'Lunch'),
              Tab(text: 'Snacks'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMenuList(theme, menuItems.where((item) => item['category'] == 'Breakfast').toList()),
            _buildMenuList(theme, menuItems.where((item) => item['category'] == 'Lunch').toList()),
            _buildMenuList(theme, menuItems.where((item) => item['category'] == 'Snacks').toList()),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuList(ThemeData theme, List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No items available right now.',
          style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = items[index];
        final color = item['color'] as Color;

        return Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    item['icon'] as IconData,
                    color: color,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'] as String,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.titleLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: (item['tags'] as List<String>).map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item['price'] as String,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFDB8750),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDB8750),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      minimumSize: Size.zero,
                    ),
                    child: const Text('Order', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
