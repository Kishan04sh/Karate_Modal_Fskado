import 'package:flutter/material.dart';

import '../Constant/Constant.dart';

class Belt {
  final int id;
  final String beltName;
  final int beltLevel;
  final String fee;
  final Color color;

  Belt({
    required this.id,
    required this.beltName,
    required this.beltLevel,
    required this.fee,
    required this.color,
  });

  factory Belt.fromJson(Map<String, dynamic> json) {
    String colorName = json['color'] ?? '';
    Color beltColor = colorOptions[colorName] ?? Colors.deepPurple.shade200;  // Fallback color

    return Belt(
      id: int.tryParse(json['id'].toString()) ?? 0,
      beltName: json['belt_name'] ?? '',
      beltLevel: int.tryParse(json['belt_level'].toString()) ?? 0,
      fee: json['fee'] ?? '',
      color: beltColor,
    );
  }

}
