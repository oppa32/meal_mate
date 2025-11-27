# meal_mate

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


# Meal Mate - Food Management & Sustainability App

## 📱 Project Information
**Project Title:** Meal Mate  
**Subject:** Mobile Application Development  
**Goal:** To help users organize kitchen inventory, reduce food waste, and plan meals efficiently.  
**Target Market:** Households, Students, and Environmentally Conscious Individuals.

## 👥 Team Members
1. **UCAG, JENNIFER** (Developer / Lead)
2. **SUAMER, MARY ROSE** (Designer / UI)
3. **SALUNDAGUIT, HENJIEL** (Researcher / Data)
4. **DOLOERAS, PATRICIA** (Tester / QA)

---

## 🚀 Key Features (MVP)
* **Inventory Management:** Add and track food items (Vegetables, Meats, Dairy, etc.).
* **Expiry Alerts:** Automated local notifications send reminders 1 day before an item expires.
* **Dashboard Stats:** Visual summary of total items and items expiring soon.
* **Recipe Suggestions:** Smart algorithm that suggests meals based on current inventory.
* **Waste Tracking:** Mark items as "Consumed" or "Wasted" to track habits.

---

## 🛠️ Tech Stack
* **Framework:** Flutter (Dart)
* **Database:** SQLite (via `sqflite`) for offline storage.
* **Notifications:** `flutter_local_notifications` for expiry alerts.
* **Date Handling:** `intl` package for formatting.
* **Architecture:** MVC (Model-View-Controller).

---

## 📂 Project Structure
```text
lib/
├── db/
│   └── database_helper.dart      # SQLite Logic (CRUD)
├── models/
│   └── food_item.dart            # Data Model
├── services/
│   └── notification_service.dart # Expiry Alert Logic
├── screens/
│   ├── splash_screen.dart        # Intro / Branding
│   ├── dashboard_screen.dart     # Home & Stats
│   ├── add_item_screen.dart      # Input Form
│   ├── inventory_screen.dart     # Food List & Actions
│   ├── recipe_screen.dart        # Suggestions
│   └── settings_screen.dart      # Team Info & Reset
└── main.dart                     # App Entry & Theme