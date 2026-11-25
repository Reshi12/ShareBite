import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Everything we collect. Add a row here and it appears in the app.
class RecycleCategory {
  const RecycleCategory(this.id, this.label, this.hint, this.icon);
  final String id, label, hint;
  final IconData icon;
}

const recycleCategories = <RecycleCategory>[
  RecycleCategory('paper', 'Paper & cardboard', 'Newspapers, books, boxes', Icons.description_rounded),
  RecycleCategory('plastic', 'Plastic', 'Bottles, containers, packaging', Icons.local_drink_rounded),
  RecycleCategory('glass', 'Glass', 'Bottles and jars', Icons.wine_bar_rounded),
  RecycleCategory('metal', 'Metal & cans', 'Tins, utensils, scrap', Icons.hardware_rounded),
  RecycleCategory('ewaste', 'E-waste', 'Phones, chargers, appliances', Icons.devices_other_rounded),
  RecycleCategory('textile', 'Clothes & textiles', 'Clothes, bags, linen', Icons.checkroom_rounded),
  RecycleCategory('battery', 'Batteries', 'Household and lead-acid', Icons.battery_charging_full_rounded),
  RecycleCategory('organic', 'Food & garden waste', 'Kitchen scraps, leaves', Icons.eco_rounded),
  RecycleCategory('furniture', 'Furniture & bulky', 'Beds, sofas, mattresses', Icons.chair_rounded),
  RecycleCategory('other', 'Something else', 'Tell us in the notes', Icons.category_rounded),
];

RecycleCategory categoryById(String id) =>
    recycleCategories.firstWhere((c) => c.id == id, orElse: () => recycleCategories.last);

const recycleWeights = ['Under 5 kg', '5 – 20 kg', '20 – 50 kg', 'Over 50 kg'];
const recycleSlots = ['Morning, 9 am – 12 pm', 'Afternoon, 12 pm – 4 pm', 'Evening, 4 pm – 7 pm'];

class RecycleStatus {
  static const pending = 'pending';
  static const scheduled = 'scheduled';
  static const completed = 'completed';
  static const rejected = 'rejected';
  static const cancelled = 'cancelled';
}

CollectionReference<Map<String, dynamic>> recycleRequests() =>
    FirebaseFirestore.instance.collection('recycle_requests');
