import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class StorageService {
  static Future<File> _dataFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/journal_data.json');
  }

  static Future<List<JournalEntry>> loadEntries() async {
    try {
      final f = await _dataFile();
      if (await f.exists()) {
        final s = await f.readAsString();
        return JournalEntry.listFromJson(s);
      }
    } catch (_) {}
    return [];
  }

  static Future<void> saveEntries(List<JournalEntry> list) async {
    final f = await _dataFile();
    await f.writeAsString(JournalEntry.listToJson(list));
  }
}
