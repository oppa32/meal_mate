import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/food_item.dart';
import 'add_item_screen.dart';
import 'inventory_screen.dart';
import 'recipe_screen.dart';
import 'settings_screen.dart'; // Added Import

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _expiringSoonCount = 0;
  int _totalItems = 0;

  @override
  void initState() {
    super.initState();
    _refreshStats();
  }

  Future<void> _refreshStats() async {
    final items = await DatabaseHelper.instance.getActiveFoodItems();
    final now = DateTime.now();

    int expiring = 0;
    for (var item in items) {
      final diff = item.expiryDate.difference(now).inDays;
      if (diff <= 3 && diff >= -1) {
        expiring++;
      }
    }

    setState(() {
      _totalItems = items.length;
      _expiringSoonCount = expiring;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meal Mate Dashboard')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Hello! 👋\nLet's manage your kitchen.",
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32)),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                    child: _buildSummaryCard('Total Items', '$_totalItems',
                        Icons.kitchen, Colors.blue)),
                const SizedBox(width: 15),
                Expanded(
                    child: _buildSummaryCard(
                        'Expiring Soon',
                        '$_expiringSoonCount',
                        Icons.warning_amber_rounded,
                        Colors.orange)),
              ],
            ),
            const SizedBox(height: 30),
            const Text("Quick Actions",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              children: [
                _buildActionCard(context, 'My Inventory', Icons.list_alt,
                    Colors.teal, const InventoryScreen()),
                _buildActionCard(context, 'Add Item', Icons.add_circle_outline,
                    Colors.green, const AddItemScreen()),
                _buildActionCard(context, 'Recipe Ideas', Icons.menu_book,
                    Colors.redAccent, const RecipeScreen()),
                // SETTINGS CARD IS NOW LINKED
                _buildActionCard(context, 'Settings', Icons.settings,
                    Colors.grey, const SettingsScreen()),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AddItemScreen()));
          _refreshStats();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSummaryCard(
      String title, String count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 30, color: color),
          const SizedBox(height: 10),
          Text(count,
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: TextStyle(color: color.withOpacity(0.8))),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon,
      Color color, Widget? page) {
    return InkWell(
      onTap: page == null
          ? null
          : () async {
              await Navigator.push(
                  context, MaterialPageRoute(builder: (_) => page));
              _refreshStats();
            },
      child: Card(
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              radius: 25,
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 15),
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
