import 'package:flutter/foundation.dart';

@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.isDone,
    required this.createdBy,
    required this.lastUpdatedBy,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final bool isDone;
  final String createdBy;
  final String lastUpdatedBy;
  final DateTime updatedAt;

  Task copyWith({
    String? title,
    bool? isDone,
    String? lastUpdatedBy,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      createdBy: createdBy,
      lastUpdatedBy: lastUpdatedBy ?? this.lastUpdatedBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

