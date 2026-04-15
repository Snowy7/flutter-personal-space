import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Simple JSON-file storage. Reads/writes a single file per collection.
class Storage {
  Storage._();
  static final Storage instance = Storage._();

  Future<Directory> _dir() async =>
      await getApplicationDocumentsDirectory();

  Future<File> _file(String name) async =>
      File('${(await _dir()).path}/$name.json');

  Future<List<Map<String, dynamic>>> readList(String name) async {
    final f = await _file(name);
    if (!await f.exists()) return [];
    try {
      final txt = await f.readAsString();
      if (txt.isEmpty) return [];
      final raw = jsonDecode(txt);
      if (raw is! List) return [];
      return raw.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeList(String name, List<Map<String, dynamic>> items) async {
    final f = await _file(name);
    await f.writeAsString(jsonEncode(items));
  }
}
