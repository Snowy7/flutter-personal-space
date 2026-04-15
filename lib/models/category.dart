import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class WorkspaceCategory {
  WorkspaceCategory({
    String? id,
    required this.name,
    required this.subtitle,
    required this.color,
    required this.icon,
    this.starred = false,
  }) : id = id ?? const Uuid().v4();

  final String id;
  String name;
  String subtitle;
  Color color;
  IconData icon;
  bool starred;
}
