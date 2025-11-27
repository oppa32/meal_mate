import 'package:flutter/material.dart';
import 'home_view.dart';
import 'inventory_screen.dart';
import 'recipe_screen.dart';
import 'settings_screen.dart';
import 'add_item_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Use a key to force rebuilds
  Key _homeKey = UniqueKey();
  Key _inventoryKey = UniqueKey();

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // We define screens inside build to pass the keys
    final List<Widget> screens = [
      HomeView(key: _homeKey), // Tab 0
      InventoryScreen(key: _inventoryKey), // Tab 1
      const RecipeScreen(), // Tab 2
      const SettingsScreen(), // Tab 3
    ];

    return Scaffold(
      body: screens[_currentIndex], // Display current tab

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2E7D32),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30, color: Colors.white),
        onPressed: () async {
          // Open Add Screen
          final result = await Navigator.push(context,
              MaterialPageRoute(builder: (context) => const AddItemScreen()));

          // If Item Added Successfully
          if (result == true) {
            if (mounted) {
              // 1. Show Notification
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(children: const [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 10),
                    Text("Item Added Successfully!")
                  ]),
                  backgroundColor: const Color(0xFF2E7D32),
                  behavior: SnackBarBehavior.floating,
                  margin: const EdgeInsets.all(20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );

              // 2. FORCE REFRESH HOME & INVENTORY
              setState(() {
                _homeKey = UniqueKey(); // Change key = Rebuild Home
                _inventoryKey = UniqueKey(); // Change key = Rebuild Inventory
              });
            }
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Colors.white,
        elevation: 10,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavIcon(Icons.dashboard_rounded, "Home", 0),
              _buildNavIcon(Icons.inventory_2_rounded, "Inventory", 1),
              const SizedBox(width: 40),
              _buildNavIcon(Icons.menu_book_rounded, "Recipes", 2),
              _buildNavIcon(Icons.person_rounded, "Profile", 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => _onTabTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon,
              color: isSelected ? const Color(0xFF2E7D32) : Colors.grey,
              size: 26),
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? const Color(0xFF2E7D32) : Colors.grey,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
