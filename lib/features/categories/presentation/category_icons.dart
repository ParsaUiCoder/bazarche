import 'package:flutter/material.dart';

const Map<String, IconData> categoryIcons = {
  'smartphone': Icons.smartphone_rounded,
  'laptop': Icons.laptop_mac_rounded,
  'kitchen': Icons.kitchen_rounded,
  'clothes': Icons.checkroom_rounded,
  'headphones': Icons.headphones_rounded,
  'tools': Icons.handyman_rounded,
  'hardware': Icons.hardware_rounded,
  'plumbing': Icons.plumbing_rounded,
  'electric': Icons.electrical_services_rounded,
  'construction': Icons.construction_rounded,
  'carpenter': Icons.carpenter_rounded,
  'paint': Icons.format_paint_rounded,
  'repair': Icons.home_repair_service_rounded,
  'category': Icons.category_rounded,
};

IconData categoryIcon(String key) =>
    categoryIcons[key] ?? Icons.category_rounded;