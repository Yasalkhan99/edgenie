import 'package:equatable/equatable.dart';

class UserProgress extends Equatable {
  final String id;
  final String userId;
  final String subjectId;
  final String? topicId;
  final int totalAttempted;
  final int totalCorrect;
  final double accuracy;
  final DateTime? lastAttemptAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProgress({
    required this.id,
    required this.userId,
    required this.subjectId,
    this.topicId,
    required this.totalAttempted,
    required this.totalCorrect,
    required this.accuracy,
    this.lastAttemptAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      subjectId: json['subject_id'] as String,
      topicId: json['topic_id'] as String?,
      totalAttempted: json['total_attempted'] as int? ?? 0,
      totalCorrect: json['total_correct'] as int? ?? 0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0.0,
      lastAttemptAt: json['last_attempt_at'] != null
          ? DateTime.parse(json['last_attempt_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'subject_id': subjectId,
      'topic_id': topicId,
      'total_attempted': totalAttempted,
      'total_correct': totalCorrect,
      'accuracy': accuracy,
      'last_attempt_at': lastAttemptAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory UserProgress.empty() {
    return UserProgress(
      id: '',
      userId: '',
      subjectId: '',
      totalAttempted: 0,
      totalCorrect: 0,
      accuracy: 0.0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    id, userId, subjectId, topicId, totalAttempted, 
    totalCorrect, accuracy, lastAttemptAt, createdAt, updatedAt
  ];
}

class UserProfile extends Equatable {
  final String id;
  final String? username;
  final String? fullName;
  final String? avatarUrl;
  final int currentStreak;
  final int totalPoints;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    this.username,
    this.fullName,
    this.avatarUrl,
    required this.currentStreak,
    required this.totalPoints,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      username: json['username'] as String?,
      fullName: json['full_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      currentStreak: json['current_streak'] as int? ?? 0,
      totalPoints: json['total_points'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'current_streak': currentStreak,
      'total_points': totalPoints,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id, username, fullName, avatarUrl, currentStreak, 
    totalPoints, createdAt, updatedAt
  ];
}

