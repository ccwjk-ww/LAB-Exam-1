class Homework {
  final String id;
  final String title;
  final String description;
  final String dueDate;

  Homework({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate,
    };
  }

  factory Homework.fromJson(Map<String, dynamic> json) {
    return Homework(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      dueDate: json['dueDate'],
    );
  }

  Homework copyWith({
    String? id,
    String? title,
    String? description,
    String? dueDate,
  }) {
    return Homework(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}