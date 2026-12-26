import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/date_utils.dart';

/// Something the user wants to do every day, with the days it was done.
/// Streaks are not stored; `Streaks` computes them from [doneDays].
@immutable
class Habit {
  /// [doneDays] may have any time of day; only their dates are kept.
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Iterable<DateTime> doneDays = const [],
    required this.createdAt,
    required this.updatedAt,
  }) : doneDays = Set.unmodifiable(doneDays.map(AppDates.dayOf));

  /// New habit with a fresh UUID; [now] sets both `createdAt` and `updatedAt`.
  factory Habit.create({
    required String name,
    required String emoji,
    required int color,
    required DateTime now,
  }) => Habit(
    id: const Uuid().v4(),
    name: name,
    emoji: emoji,
    color: color,
    createdAt: now,
    updatedAt: now,
  );

  /// Throws [FormatException] when a field is missing or malformed.
  factory Habit.fromJson(Map<String, dynamic> json) {
    final id = _field<String>(json, 'id');
    if (id.isEmpty) throw const FormatException('Invalid habit: empty id');
    final createdAt = _date(json, 'createdAt');
    return Habit(
      id: id,
      name: _field<String>(json, 'name'),
      emoji: _field<String>(json, 'emoji'),
      color: _field<int>(json, 'color'),
      doneDays: [
        for (final key in _field<List<dynamic>>(json, 'doneDays'))
          if (key is String)
            AppDates.parseDayKey(key)
          else
            throw FormatException('Invalid habit: bad done day "$key"'),
      ],
      createdAt: createdAt,
      updatedAt: json['updatedAt'] == null
          ? createdAt
          : _date(json, 'updatedAt'),
    );
  }

  final String id;
  final String name;
  final String emoji;

  /// ARGB, like the picked colors in `AppSettings`.
  final int color;

  /// Local midnights of the days this habit was done.
  final Set<DateTime> doneDays;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool isDoneOn(DateTime day) => doneDays.contains(AppDates.dayOf(day));

  Habit copyWith({
    String? name,
    String? emoji,
    int? color,
    Iterable<DateTime>? doneDays,
    DateTime? updatedAt,
  }) => Habit(
    id: id,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    color: color ?? this.color,
    doneDays: doneDays ?? this.doneDays,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  /// Days are written as sorted day keys ("2026-12-25"), without a time zone,
  /// so a check stays on its date when the user travels.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'color': color,
    'doneDays': doneDays.map(AppDates.dayKey).toList()..sort(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  static T _field<T>(Map<String, dynamic> json, String name) {
    final value = json[name];
    if (value is T) return value;
    throw FormatException('Invalid habit: bad $name "$value"');
  }

  static DateTime _date(Map<String, dynamic> json, String name) {
    final parsed = DateTime.tryParse(_field<String>(json, name));
    if (parsed != null) return parsed;
    throw FormatException('Invalid habit: bad $name "${json[name]}"');
  }

  @override
  bool operator ==(Object other) =>
      other is Habit &&
      other.id == id &&
      other.name == name &&
      other.emoji == emoji &&
      other.color == color &&
      setEquals(other.doneDays, doneDays) &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    emoji,
    color,
    Object.hashAllUnordered(doneDays),
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'Habit($id, $name, ${doneDays.length} done days)';
}
