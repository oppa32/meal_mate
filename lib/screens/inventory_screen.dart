import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/food_item.dart';
import '../services/notification_service.dart';
import 'edit_item_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<FoodItem>> _activeListFuture;
  late Future<List<FoodItem>> _historyListFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _refreshLists();
  }

  void _refreshLists() {
    setState(() {
      _activeListFuture = DatabaseHelper.instance.getActiveFoodItems();
      _historyListFuture = DatabaseHelper.instance.getHistoryItems();
    });
  }

  Color _getExpiryColor(DateTime expiry) {
    final daysLeft = expiry.difference(DateTime.now()).inDays;
    if (daysLeft < 0) return Colors.red.shade900;
    if (daysLeft <= 3) return Colors.orange;
    return Colors.green;
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // --- DELETE ALL HISTORY FUNCTION ---
  Future<void> _clearHistory() async {
    // Logic: Get all history items and delete them one by one
    // (For better performance in real apps, use a raw SQL query like 'DELETE FROM food_items WHERE status != 0')
    final history = await DatabaseHelper.instance.getHistoryItems();
    for (var item in history) {
      await DatabaseHelper.instance.deleteFood(item.id!);
    }
    _refreshLists();
    _showSnack("History Cleared!", Colors.red);
  }

  // --- OPTIONS FOR ACTIVE ITEMS ---
  void _showActiveItemOptions(FoodItem item) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.name,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32))),
              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Edit Details'),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => EditItemScreen(item: item)));
                  if (result == true) _refreshLists();
                },
              ),
              const Divider(),
              ListTile(
                leading:
                    const Icon(Icons.check_circle_outline, color: Colors.green),
                title: const Text('Mark as Consumed'),
                subtitle: const Text('I used/ate this item'),
                onTap: () async {
                  Navigator.pop(context);
                  await DatabaseHelper.instance.updateFood(FoodItem(
                      id: item.id,
                      name: item.name,
                      category: item.category,
                      expiryDate: item.expiryDate,
                      quantity: item.quantity,
                      status: 1));
                  _refreshLists();
                  _showSnack("Moved to History (Consumed)", Colors.green);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.orange),
                title: const Text('Mark as Wasted'),
                subtitle: const Text('Expired or thrown away'),
                onTap: () async {
                  Navigator.pop(context);
                  await DatabaseHelper.instance.updateFood(FoodItem(
                      id: item.id,
                      name: item.name,
                      category: item.category,
                      expiryDate: item.expiryDate,
                      quantity: item.quantity,
                      status: 2));
                  _refreshLists();
                  _showSnack("Moved to History (Wasted)", Colors.orange);
                },
              ),

              const Divider(),

              // --- ADDED: DELETE PERMANENTLY FOR ACTIVE ITEMS ---
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text('Delete Permanently'),
                subtitle: const Text('Remove from list completely'),
                onTap: () async {
                  Navigator.pop(context);
                  await DatabaseHelper.instance.deleteFood(item.id!);
                  await NotificationService()
                      .cancelNotification(item.id!); // Cancel alert
                  _refreshLists();
                  _showSnack("Item deleted permanently", Colors.red);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- OPTIONS FOR HISTORY ITEMS ---
  void _showHistoryItemOptions(FoodItem item) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.name,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.restore, color: Colors.blue),
                title: const Text('Restore to Inventory'),
                subtitle: const Text('Put back in stock'),
                onTap: () async {
                  Navigator.pop(context);
                  await DatabaseHelper.instance.updateFood(FoodItem(
                      id: item.id,
                      name: item.name,
                      category: item.category,
                      expiryDate: item.expiryDate,
                      quantity: item.quantity,
                      status: 0));
                  _refreshLists();
                  _showSnack("Restored to Inventory", Colors.blue);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text('Delete Record'),
                onTap: () async {
                  Navigator.pop(context);
                  await DatabaseHelper.instance.deleteFood(item.id!);
                  _refreshLists();
                  _showSnack("Record deleted", Colors.red);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('My Inventory',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2E7D32),
        elevation: 0,
        automaticallyImplyLeading: false,

        // --- ACTIONS: Clear History Button ---
        actions: [
          // Show Trash icon only if on History Tab (Index 1)
          if (_tabController.index == 1)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.red),
              tooltip: 'Clear History',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Clear History?"),
                    content: const Text(
                        "This will delete all consumed/wasted logs."),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel")),
                      TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _clearHistory();
                          },
                          child: const Text("Clear",
                              style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
              },
            ),
        ],

        bottom: TabBar(
          controller: _tabController,
          onTap: (index) =>
              setState(() {}), // Rebuild to show/hide Clear button
          labelColor: const Color(0xFF2E7D32),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF2E7D32),
          tabs: const [
            Tab(icon: Icon(Icons.kitchen), text: "Current Stock"),
            Tab(icon: Icon(Icons.history), text: "History Log"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildActiveList(),
          _buildHistoryList(),
        ],
      ),
    );
  }

  Widget _buildActiveList() {
    return FutureBuilder<List<FoodItem>>(
      future: _activeListFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.isEmpty)
          return const Center(
              child: Text('Kitchen is empty!',
                  style: TextStyle(color: Colors.grey)));

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = snapshot.data![index];
            final expiryColor = _getExpiryColor(item.expiryDate);
            final dateString = DateFormat('MMM dd').format(item.expiryDate);

            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: expiryColor.withOpacity(0.1),
                      shape: BoxShape.circle),
                  child: Icon(Icons.fastfood, color: expiryColor),
                ),
                title: Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${item.quantity} • Expires: $dateString'),
                trailing: IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () => _showActiveItemOptions(item)),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHistoryList() {
    return FutureBuilder<List<FoodItem>>(
      future: _historyListFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.isEmpty)
          return const Center(
              child: Text('No history records yet.',
                  style: TextStyle(color: Colors.grey)));

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = snapshot.data![index];
            bool isConsumed = item.status == 1;
            Color statusColor = isConsumed ? Colors.green : Colors.orange;
            IconData statusIcon =
                isConsumed ? Icons.restaurant : Icons.delete_outline;
            String statusText = isConsumed ? "Consumed" : "Wasted";

            return Card(
              color: Colors.grey[50],
              elevation: 1,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      shape: BoxShape.circle),
                  child: Icon(statusIcon, color: statusColor),
                ),
                title: Text(item.name,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey[600])),
                subtitle: Text('$statusText • ${item.quantity}',
                    style: TextStyle(
                        color: statusColor, fontWeight: FontWeight.bold)),
                trailing: IconButton(
                  icon: const Icon(Icons.more_horiz),
                  onPressed: () => _showHistoryItemOptions(item),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
