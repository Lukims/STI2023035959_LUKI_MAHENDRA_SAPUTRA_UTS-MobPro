import 'dart:convert';

class JournalEntry {
  String id;
  String title;
  String description;
  DateTime dateTime;
  String? imagePath;

  JournalEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    this.imagePath,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
    id: j['id'],
    title: j['title'],
    description: j['description'],
    dateTime: DateTime.parse(j['dateTime']),
    imagePath: j['imagePath'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'dateTime': dateTime.toIso8601String(),
    'imagePath': imagePath,
  };

  static List<JournalEntry> listFromJson(String jsonStr) =>
      (jsonDecode(jsonStr) as List)
          .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
          .toList();

  static String listToJson(List<JournalEntry> notes) =>
      jsonEncode(notes.map((e) => e.toJson()).toList());
}

// NOTE: need dart:convert import
