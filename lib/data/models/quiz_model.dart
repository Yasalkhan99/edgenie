import 'package:equatable/equatable.dart';
import 'question_model.dart';

class Quiz extends Equatable {
  final String id;
  final String userId;
  final String? topicId;
  final String title;
  final int totalQuestions;
  final List<Question> questions;
  final DateTime createdAt;

  const Quiz({
    required this.id,
    required this.userId,
    this.topicId,
    required this.title,
    required this.totalQuestions,
    required this.questions,
    required this.createdAt,
  });

  factory Quiz.fromJson(Map<String, dynamic> json, List<Question> questions) {
    return Quiz(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      topicId: json['topic_id'] as String?,
      title: json['title'] as String,
      totalQuestions: json['total_questions'] as int,
      questions: questions,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'topic_id': topicId,
      'title': title,
      'total_questions': totalQuestions,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, userId, topicId, title, totalQuestions, questions, createdAt];
}

class QuizAttempt extends Equatable {
  final String id;
  final String quizId;
  final String userId;
  final int score;
  final int totalQuestions;
  final int correctAnswers;
  final int? timeTaken;
  final String status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final Map<String, dynamic> answers;

  const QuizAttempt({
    required this.id,
    required this.quizId,
    required this.userId,
    required this.score,
    required this.totalQuestions,
    required this.correctAnswers,
    this.timeTaken,
    required this.status,
    required this.startedAt,
    this.completedAt,
    required this.answers,
  });

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    return QuizAttempt(
      id: json['id'] as String,
      quizId: json['quiz_id'] as String,
      userId: json['user_id'] as String,
      score: json['score'] as int? ?? 0,
      totalQuestions: json['total_questions'] as int,
      correctAnswers: json['correct_answers'] as int? ?? 0,
      timeTaken: json['time_taken'] as int?,
      status: json['status'] as String? ?? 'in_progress',
      startedAt: DateTime.parse(json['started_at'] as String),
      completedAt: json['completed_at'] != null 
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      answers: json['answers'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quiz_id': quizId,
      'user_id': userId,
      'score': score,
      'total_questions': totalQuestions,
      'correct_answers': correctAnswers,
      'time_taken': timeTaken,
      'status': status,
      'started_at': startedAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'answers': answers,
    };
  }

  @override
  List<Object?> get props => [
    id, quizId, userId, score, totalQuestions, correctAnswers, 
    timeTaken, status, startedAt, completedAt, answers
  ];
}

