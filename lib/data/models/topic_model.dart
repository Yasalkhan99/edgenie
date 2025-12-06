import 'package:equatable/equatable.dart';

class Topic extends Equatable {
  final String id;
  final String subjectId;
  final String name;
  final String? description;
  final int orderIndex;
  final int totalQuestions;
  final DateTime createdAt;

  const Topic({
    required this.id,
    required this.subjectId,
    required this.name,
    this.description,
    required this.orderIndex,
    required this.totalQuestions,
    required this.createdAt,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      subjectId: json['subject_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      orderIndex: json['order_index'] as int? ?? 0,
      totalQuestions: json['total_questions'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject_id': subjectId,
      'name': name,
      'description': description,
      'order_index': orderIndex,
      'total_questions': totalQuestions,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, subjectId, name, description, orderIndex, totalQuestions, createdAt];
}

