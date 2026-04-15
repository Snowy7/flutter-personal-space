import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import '../theme/app_colors.dart';

class _Preset {
  const _Preset(this.name, this.subtitle, this.color, this.icon);
  final String name;
  final String subtitle;
  final Color color;
  final IconData icon;
}

class CategoryProvider extends ChangeNotifier {
  CategoryProvider() {
    _load();
  }

  static const _key = 'categories_v1';

  /// Default starter list — user can delete / add freely. We seed these so
  /// the Lists screen isn't empty on first open.
  static final List<_Preset> _presets = [
    _Preset('Inbox', 'New and incoming tasks', AppColors.brand,
        LucideIcons.inbox),
    _Preset('Work', 'Tasks & priorities', AppColors.red,
        LucideIcons.briefcase),
    _Preset('Personal', 'Notes just for you', AppColors.amber,
        LucideIcons.user),
    _Preset('Finance', 'Budgets & bills', AppColors.green, LucideIcons.wallet),
    _Preset('Home', 'Chores & upkeep', AppColors.orange, LucideIcons.home),
  ];

  final List<WorkspaceCategory> _items = [];
  bool _loaded = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      // First launch — seed presets.
      _items.addAll(_presets.map((p) => WorkspaceCategory(
            name: p.name,
            subtitle: p.subtitle,
            color: p.color,
            icon: p.icon,
          )));
      await _save();
    } else {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _items
        ..clear()
        ..addAll(list.map(_fromJson));
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(_items.map(_toJson).toList()));
  }

  Map<String, dynamic> _toJson(WorkspaceCategory c) => {
        'id': c.id,
        'name': c.name,
        'subtitle': c.subtitle,
        'color': c.color.toARGB32(),
        'icon': c.icon.codePoint,
        'iconFontFamily': c.icon.fontFamily,
        'iconFontPackage': c.icon.fontPackage,
        'starred': c.starred,
      };

  WorkspaceCategory _fromJson(Map<String, dynamic> j) => WorkspaceCategory(
        id: j['id'] as String?,
        name: j['name'] as String,
        subtitle: j['subtitle'] as String,
        color: Color(j['color'] as int),
        icon: IconData(
          j['icon'] as int,
          fontFamily: j['iconFontFamily'] as String?,
          fontPackage: j['iconFontPackage'] as String?,
        ),
        starred: j['starred'] as bool? ?? false,
      );

  List<WorkspaceCategory> get all => List.unmodifiable(_items);
  bool get loaded => _loaded;

  WorkspaceCategory? byId(String? id) {
    if (id == null) return null;
    for (final c in _items) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> toggleStar(String id) async {
    final c = byId(id);
    if (c == null) return;
    c.starred = !c.starred;
    notifyListeners();
    await _save();
  }

  Future<void> add(WorkspaceCategory c) async {
    _items.add(c);
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    _items.removeWhere((c) => c.id == id);
    notifyListeners();
    await _save();
  }
}
