import 'dart:convert';

enum EntryType { morning, evening }

class JournalEntry {
  final String id;
  final DateTime date;
  final EntryType type;
  final String? morningReflection;
  final String? whatWentWell;
  final String? whatWentWrong;
  final String? improvement;
  final bool withinMyControl;

  const JournalEntry({
    required this.id,
    required this.date,
    required this.type,
    this.morningReflection,
    this.whatWentWell,
    this.whatWentWrong,
    this.improvement,
    this.withinMyControl = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'type': type.name,
        'morningReflection': morningReflection,
        'whatWentWell': whatWentWell,
        'whatWentWrong': whatWentWrong,
        'improvement': improvement,
        'withinMyControl': withinMyControl,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        type: EntryType.values.byName(json['type'] as String),
        morningReflection: json['morningReflection'] as String?,
        whatWentWell: json['whatWentWell'] as String?,
        whatWentWrong: json['whatWentWrong'] as String?,
        improvement: json['improvement'] as String?,
        withinMyControl: (json['withinMyControl'] as bool?) ?? true,
      );

  JournalEntry copyWith({
    String? morningReflection,
    String? whatWentWell,
    String? whatWentWrong,
    String? improvement,
    bool? withinMyControl,
  }) =>
      JournalEntry(
        id: id,
        date: date,
        type: type,
        morningReflection: morningReflection ?? this.morningReflection,
        whatWentWell: whatWentWell ?? this.whatWentWell,
        whatWentWrong: whatWentWrong ?? this.whatWentWrong,
        improvement: improvement ?? this.improvement,
        withinMyControl: withinMyControl ?? this.withinMyControl,
      );

  String encode() => jsonEncode(toJson());

  static JournalEntry decode(String source) =>
      JournalEntry.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
