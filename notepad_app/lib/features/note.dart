import 'dart:convert';
import 'package:flutter/material.dart';

class Note {
  final int id;
  final String title;
  final String subtitle;
  final DateTime dateTime;
  final Color color;

  Note({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.dateTime,
    Color? color,
  }) : color = color ?? Colors.white;

  static const String tableName = 'notes';
  static const String colId = 'id';
  static const String colTitle = 'title';
  static const String colSubtitle = 'subtitle';
  static const String colDateTime = 'dateTime';
  static const String colColor = 'color';

  static const String createTable =
      '''
    CREATE TABLE IF NOT EXISTS $tableName(
      $colId INTEGER PRIMARY KEY,
      $colTitle TEXT,
      $colSubtitle TEXT,
      $colDateTime INTEGER,
      $colColor INTEGER
    )
  ''';

  Note copyWith({
    int? id,
    String? title,
    String? subtitle,
    DateTime? dateTime,
    Color? color,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      dateTime: dateTime ?? this.dateTime,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      colId: id,
      colTitle: title,
      colSubtitle: subtitle,
      colDateTime: dateTime.millisecondsSinceEpoch,
      colColor: color.value,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map[colId] as int,
      title: map[colTitle] as String,
      subtitle: map[colSubtitle] as String,
      dateTime: DateTime.fromMillisecondsSinceEpoch(map[colDateTime] as int),
      color: Color(map[colColor] as int? ?? Colors.white.value),
    );
  }

  String toJson() => json.encode(toMap());

  factory Note.fromJson(String source) =>
      Note.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Note(id: $id, title: $title, subtitle: $subtitle, dateTime: $dateTime, color: $color)';
  }

  @override
  bool operator ==(covariant Note other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.dateTime == dateTime &&
        other.color == color;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        subtitle.hashCode ^
        dateTime.hashCode ^
        color.hashCode;
  }
}
