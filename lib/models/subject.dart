import 'homework.dart';

class Subject {
  final String id;
  final String name;
  final String createdDate;
  final List<Homework> homeworks;

  Subject({
    required this.id,
    required this.name,
    required this.createdDate,
    List<Homework>? homeworks,
  }) : homeworks = homeworks ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdDate': createdDate,
      'homeworks': homeworks.map((h) => h.toJson()).toList(),
    };
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'],
      name: json['name'],
      createdDate: json['createdDate'],
      homeworks: (json['homeworks'] as List<dynamic>?)
          ?.map((h) => Homework.fromJson(h))
          .toList() ??
          [],
    );
  }

  Subject copyWith({
    String? id,
    String? name,
    String? createdDate,
    List<Homework>? homeworks,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      createdDate: createdDate ?? this.createdDate,
      homeworks: homeworks ?? this.homeworks,
    );
  }
}