import 'enums.dart';

class ChecklistItem {
  final String id;
  final String title;
  final String description;
  final ChecklistCategory category;
  final String source;
  final bool completed;

  const ChecklistItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.source,
    this.completed = false,
  });

  ChecklistItem copyWith({bool? completed}) => ChecklistItem(
        id: id,
        title: title,
        description: description,
        category: category,
        source: source,
        completed: completed ?? this.completed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'source': source,
        'completed': completed,
      };

  factory ChecklistItem.fromJson(Map<dynamic, dynamic> json) => ChecklistItem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        category: ChecklistCategory.values.byName(json['category'] as String),
        source: json['source'] as String,
        completed: json['completed'] as bool? ?? false,
      );
}
