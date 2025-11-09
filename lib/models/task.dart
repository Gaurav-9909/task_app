enum TaskStatus { todo, inProgress, done }

class Task {
  final int id;
  final int listId;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final int priority;
  final TaskStatus status;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  Task({
    required this.id,
    required this.listId,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    required this.status,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  Task copyWith({
    int? id,
    int? listId,
    String? title,
    String? description,
    DateTime? dueDate,
    int? priority,
    TaskStatus? status,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return Task(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  factory Task.fromMap(Map<String, Object?> m) => Task(
    id: m['id'] as int,
    listId: m['list_id'] as int,
    title: m['title'] as String,
    description: m['description'] as String?,
    dueDate: m['due_date'] == null ? null : DateTime.fromMillisecondsSinceEpoch(m['due_date'] as int),
    priority: (m['priority'] as int?) ?? 1,
    status: TaskStatus.values[(m['status'] as int?) ?? 0],
    tags: (m['tags'] as String? ?? '').split(',').where((e) => e.trim().isNotEmpty).map((e) => e.trim()).toList(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updated_at'] as int),
    isDeleted: (m['is_deleted'] as int? ?? 0) == 1,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'list_id': listId,
    'title': title,
    'description': description,
    'due_date': dueDate?.millisecondsSinceEpoch,
    'priority': priority,
    'status': status.index,
    'tags': tags.join(','),
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'is_deleted': isDeleted ? 1 : 0,
  };
}
