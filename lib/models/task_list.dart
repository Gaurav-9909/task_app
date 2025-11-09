class TaskList {
  final int id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskList({required this.id, required this.name, required this.createdAt, required this.updatedAt});

  TaskList copyWith({int? id, String? name, DateTime? createdAt, DateTime? updatedAt}) {
    return TaskList(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory TaskList.fromMap(Map<String, Object?> m) => TaskList(
    id: m['id'] as int,
    name: m['name'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updated_at'] as int),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
  };
}
