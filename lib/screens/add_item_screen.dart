import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/food_item.dart';
import '../services/notification_service.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});
  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();

  DateTime? _expiryDate;
  String _selectedCategory = 'Vegetable';
  bool _isSaving = false; // Loading state to prevent double clicks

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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  Future<void> _saveItem() async {
    if (_formKey.currentState!.validate() && _expiryDate != null) {
      setState(() => _isSaving = true); // Start loading

      try {
        // 1. Create Model
        final newItem = FoodItem(
          name: _nameController.text,
          category: _selectedCategory,
          expiryDate: _expiryDate!,
          quantity: _qtyController.text,
          status: 0,
        );

        // 2. Save to DB
        final id = await DatabaseHelper.instance.insertFood(newItem);

        // 3. Try to Schedule Notification (Wrap in Try-Catch so it doesn't crash the app)
        try {
          await NotificationService()
              .scheduleExpiryNotification(id, newItem.name, newItem.expiryDate);
        } catch (e) {
          debugPrint("Notification Error: $e"); // Just print error, don't stop
        }

        // 4. Success! Go back.
        if (mounted) {
          Navigator.pop(context, true);
        }
      } catch (e) {
        // If DB fails
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error saving item: $e'),
              backgroundColor: Colors.red),
        );
      }
    } else if (_expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select an expiry date'),
            backgroundColor: Colors.orange),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Add New Item'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2E7D32),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // ... (Inputs remain the same) ...
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                    labelText: 'Food Name',
                    prefixIcon: Icon(Icons.restaurant_menu)),
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories
                    .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
                decoration: const InputDecoration(
                    labelText: 'Category', prefixIcon: Icon(Icons.category)),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _qtyController,
                decoration: const InputDecoration(
                    labelText: 'Quantity', prefixIcon: Icon(Icons.scale)),
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                      labelText: 'Expiry Date',
                      prefixIcon: Icon(Icons.calendar_today)),
                  child: Text(
                    _expiryDate == null
                        ? 'Select Date'
                        : DateFormat('MMM dd, yyyy').format(_expiryDate!),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveItem, // Disable if saving
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32)),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Add to Inventory',
                          style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
