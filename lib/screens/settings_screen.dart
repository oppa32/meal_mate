import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Profile & Settings',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2E7D32),
        elevation: 0,
        automaticallyImplyLeading: false, // <--- NO BACK BUTTON
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Team Header
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
            child: Text('TEAM MEMBERS',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey)),
          ),
          Card(
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                _buildMemberTile('J', 'UCAG, JENNIFER', 'Developer / Lead'),
                const Divider(height: 1, indent: 20, endIndent: 20),
                _buildMemberTile('M', 'SUAMER, MARY ROSE', 'Designer / UI'),
                const Divider(height: 1, indent: 20, endIndent: 20),
                _buildMemberTile(
                    'H', 'SALUNDAGUIT, HENJIEL', 'Researcher / Data'),
                const Divider(height: 1, indent: 20, endIndent: 20),
                _buildMemberTile('P', 'DOLOERAS, PATRICIA', 'Tester / QA'),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Data Management
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
            child: Text('SYSTEM',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey)),
          ),
          Card(
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Reset App Data'),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.grey),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Reset Data?"),
                    content: const Text(
                        "To fully reset the database and clear all items, please uninstall and reinstall the app."),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("OK")),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 30),
          const Center(
              child: Text('Meal Mate v1.0.0',
                  style: TextStyle(color: Colors.grey))),
        ],
      ),
    );
  }

  Widget _buildMemberTile(String initial, String name, String role) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFE8F5E9),
        child: Text(initial,
            style: const TextStyle(
                color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
      ),
      title: Text(name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(role, style: const TextStyle(fontSize: 12)),
    );
  }
}
