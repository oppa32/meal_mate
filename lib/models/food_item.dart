class FoodItem {
  final int? id;
  final String name;
  final String category; // e.g., "Dairy", "Vegetable", "Meat"
  final DateTime expiryDate;
  final String quantity; // e.g., "2 pcs", "1 kg"
  final int status; // 0 = Stored, 1 = Consumed, 2 = Wasted

  FoodItem({
    this.id,
    required this.name,
    required this.category,
    required this.expiryDate,
    required this.quantity,
    this.status = 0, // Default is "Stored"
  });

  // Convert to Map for Database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'expiryDate': expiryDate.toIso8601String(), // Store dates as Text
      'quantity': quantity,
      'status': status,
    };
  }

  // Convert from Database back to Code
  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      expiryDate: DateTime.parse(map['expiryDate']),
      quantity: map['quantity'],
      status: map['status'],
    );
  }
}
