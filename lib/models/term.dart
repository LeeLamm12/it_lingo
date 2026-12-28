import 'dart:convert';

import '../config/const.dart';

/// Tập mã chuyên ngành hợp lệ, lấy từ nguồn khai báo duy nhất [AppConst.majorDefs].
Set<String> get validMajors => AppConst.majorSet;

class Term {
  final String id;
  final String term;
  final String definition;
  final String major; // mã chuyên ngành trong AppConst.majorDefs
  final String example;
  final String sourceUrl;
  final List<String> aliases;
  final List<String> related; // id thuật ngữ liên quan
  final bool isFavorite;
  final int wrongCount;
  final int correctStreak; // >= 2 coi là đã thuộc

  const Term({
    required this.id,
    required this.term,
    required this.definition,
    required this.major,
    this.example = '',
    this.sourceUrl = '',
    this.aliases = const [],
    this.related = const [],
    this.isFavorite = false,
    this.wrongCount = 0,
    this.correctStreak = 0,
  });

  Term copyWith({
    String? term,
    String? definition,
    String? major,
    String? example,
    String? sourceUrl,
    List<String>? aliases,
    List<String>? related,
    bool? isFavorite,
    int? wrongCount,
    int? correctStreak,
  }) =>
      Term(
        id: id,
        term: term ?? this.term,
        definition: definition ?? this.definition,
        major: major ?? this.major,
        example: example ?? this.example,
        sourceUrl: sourceUrl ?? this.sourceUrl,
        aliases: aliases ?? this.aliases,
        related: related ?? this.related,
        isFavorite: isFavorite ?? this.isFavorite,
        wrongCount: wrongCount ?? this.wrongCount,
        correctStreak: correctStreak ?? this.correctStreak,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'term': term,
        'definition': definition,
        'major': major,
        'example': example,
        'source_url': sourceUrl,
        'aliases': jsonEncode(aliases),
        'related': jsonEncode(related),
        'is_favorite': isFavorite ? 1 : 0,
        'wrong_count': wrongCount,
        'correct_streak': correctStreak,
      };

  factory Term.fromMap(Map<String, Object?> m) => Term(
        id: m['id'] as String,
        term: m['term'] as String,
        definition: m['definition'] as String,
        major: m['major'] as String,
        example: m['example'] as String,
        sourceUrl: m['source_url'] as String,
        aliases: List<String>.from(jsonDecode(m['aliases'] as String) as List),
        related: List<String>.from(jsonDecode(m['related'] as String) as List),
        isFavorite: m['is_favorite'] == 1,
        wrongCount: m['wrong_count'] as int,
        correctStreak: m['correct_streak'] as int,
      );
}

List<Term> decodeTerms(String source) {
  final Object? decoded = jsonDecode(source);
  if (decoded is! List) {
    throw const FormatException('Dữ liệu JSON gốc phải là một danh sách.');
  }

  final terms = <Term>[];
  final seenIds = <String>{};

  for (var i = 0; i < decoded.length; i++) {
    final item = decoded[i];
    if (item is! Map) {
      throw FormatException('Mục $i phải là một đối tượng Map.');
    }

    final id = _readString(item, 'id', i);
    if (!seenIds.add(id)) {
      throw FormatException('Mục $i: trùng id "$id".');
    }

    final term = _readString(item, 'term', i);
    final definition = _readString(item, 'definition', i);
    final major = _readString(item, 'major', i);
    if (!validMajors.contains(major)) {
      throw FormatException('Mục $i: major "$major" không hợp lệ.');
    }

    final example = _readString(item, 'example', i, allowEmpty: true);
    final sourceUrl = _readString(item, 'source_url', i, allowEmpty: true);
    final aliases = _readStringList(item, 'aliases', i);
    final related = _readStringList(item, 'related', i);

    terms.add(
      Term(
        id: id,
        term: term,
        definition: definition,
        major: major,
        example: example,
        sourceUrl: sourceUrl,
        aliases: aliases,
        related: related,
      ),
    );
  }

  return terms;
}

String _readString(
  Map<Object?, Object?> map,
  String key,
  int index, {
  bool allowEmpty = false,
}) {
  final value = map[key];
  if (value is! String) {
    throw FormatException('Mục $index: "$key" phải là chuỗi.');
  }
  if (!allowEmpty && value.trim().isEmpty) {
    throw FormatException('Mục $index: "$key" không được rỗng.');
  }
  return value;
}

List<String> _readStringList(
  Map<Object?, Object?> map,
  String key,
  int index,
) {
  final value = map[key];
  if (value is! List) {
    throw FormatException('Mục $index: "$key" phải là mảng chuỗi.');
  }
  final result = <String>[];
  for (final element in value) {
    if (element is! String) {
      throw FormatException('Mục $index: phần tử của "$key" phải là chuỗi.');
    }
    result.add(element);
  }
  return result;
}
