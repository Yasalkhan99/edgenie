import 'package:equatable/equatable.dart';

class Subject extends Equatable {
  final String id;
  final String name;
  final String code;
  final String level;
  final String? iconUrl;
  final String? description;
  final DateTime createdAt;

  const Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.level,
    this.iconUrl,
    this.description,
    required this.createdAt,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      level: json['level'] as String,
      iconUrl: json['icon_url'] as String?,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'level': level,
      'icon_url': iconUrl,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, name, code, level, iconUrl, description, createdAt];
}

