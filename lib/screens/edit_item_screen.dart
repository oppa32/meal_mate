import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/food_item.dart';
import '../services/notification_service.dart';

class EditItemScreen extends StatefulWidget {
  final FoodItem item;
  const EditItemScreen({super.key, required this.item});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _qtyController;
  late DateTime _expiryDate;
  late String _selectedCategory;
  final List<String> _categories = [
    'Vegetable',
    'Fruit',
    'Meat',
    'Dairy',
    'Grains',
    'Snacks',
    'Beverage',
    'Others'
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    _qtyController = TextEditingController(text: widget.item.quantity);
    _expiryDate = widget.item.expiryDate;
    _selectedCategory = _categories.contains(widget.item.category)
        ? widget.item.category
        : 'Others';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      try {
        final updatedItem = FoodItem(
          id: widget.item.id,
          name: _nameController.text,
          category: _selectedCategory,
          expiryDate: _expiryDate,
          quantity: _qtyController.text,
          status: widget.item.status,
        );

        await DatabaseHelper.instance.updateFood(updatedItem);

        try {
          await NotificationService().cancelNotification(widget.item.id!);
          await NotificationService().scheduleExpiryNotification(
              updatedItem.id!, updatedItem.name, updatedItem.expiryDate);
        } catch (e) {
          debugPrint("Notif error: $e");
        }

        if (mounted) Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (UI Code same as before, just copy layout from previous or keep yours)
    // For brevity, I assume you keep the UI layout we made earlier.
    // Just make sure the button calls _saveChanges
    return Scaffold(
      appBar: AppBar(
          title: const Text('Edit Item'),
          leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 10),
            DropdownButtonFormField(
                value: _selectedCategory,
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!)),
            const SizedBox(height: 10),
            TextFormField(
                controller: _qtyController,
                decoration: const InputDecoration(labelText: 'Qty')),
            const SizedBox(height: 10),
            ListTile(
                title:
                    Text("Expiry: ${DateFormat('MMM dd').format(_expiryDate)}"),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: _saveChanges, child: const Text("Save Changes"))
          ]),
        ),
      ),
    );
  }
}
