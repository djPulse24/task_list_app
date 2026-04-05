import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'todo_model.g.dart';

@HiveType(typeId: 0)
class Todo extends Equatable {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final int userId;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final bool completed;

  @HiveField(4)
  final bool isLocalOnly;

  @HiveField(5)
  final bool isPendingSync;

  @HiveField(6)
  final String? localUuid;

  const Todo({
    required this.id,
    required this.userId,
    required this.title,
    required this.completed,
    this.isLocalOnly = false,
    this.isPendingSync = false,
    this.localUuid,
  });

  /// Create a local-only todo that hasn't been synced to the server yet
  factory Todo.local({
    required String title,
    required int userId,
  }) {
    return Todo(
      id: -(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      userId: userId,
      title: title,
      completed: false,
      isLocalOnly: true,
      isPendingSync: false,
      localUuid: const Uuid().v4(),
    );
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      completed: json['completed'] as bool? ?? false,
      isLocalOnly: json['isLocalOnly'] as bool? ?? false,
      isPendingSync: json['isPendingSync'] as bool? ?? false,
      localUuid: json['localUuid'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'completed': completed,
      'isLocalOnly': isLocalOnly,
      'isPendingSync': isPendingSync,
      'localUuid': localUuid,
    };
  }

  Todo copyWith({
    int? id,
    int? userId,
    String? title,
    bool? completed,
    bool? isLocalOnly,
    bool? isPendingSync,
    String? localUuid,
  }) {
    return Todo(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      isLocalOnly: isLocalOnly ?? this.isLocalOnly,
      isPendingSync: isPendingSync ?? this.isPendingSync,
      localUuid: localUuid ?? this.localUuid,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    title,
    completed,
    isLocalOnly,
    isPendingSync,
    localUuid,
  ];

  @override
  String toString() =>
      'Todo(id: $id, title: $title, completed: $completed, isLocalOnly: $isLocalOnly, localUuid: $localUuid)';
}