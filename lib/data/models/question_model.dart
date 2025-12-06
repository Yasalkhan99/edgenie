import 'package:equatable/equatable.dart';

enum QuestionType {
  mcq,
  shortAnswer;

  static QuestionType fromString(String type) {
    switch (type.toUpperCase()) {
      case 'MCQ':
        return QuestionType.mcq;
      case 'SHORT_ANSWER':
        return QuestionType.shortAnswer;
      default:
        return QuestionType.mcq;
    }
  }

  String toJson() {
    switch (this) {
      case QuestionType.mcq:
        return 'MCQ';
      case QuestionType.shortAnswer:
        return 'SHORT_ANSWER';
    }
  }
}

class Question extends Equatable {
  final String id;
  final String topicId;
  final String questionText;
  final QuestionType questionType;
  final List<String>? options;
  final String correctAnswer;
  final String? explanation;
  final String difficulty;
  final String? paperSource;
  final int marks;
  final DateTime createdAt;

  const Question({
    required this.id,
    required this.topicId,
    required this.questionText,
    required this.questionType,
    this.options,
    required this.correctAnswer,
    this.explanation,
    required this.difficulty,
    this.paperSource,
    required this.marks,
    required this.createdAt,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      topicId: json['topic_id'] as String,
      questionText: json['question_text'] as String,
      questionType: QuestionType.fromString(json['question_type'] as String),
      options: json['options'] != null 
          ? List<String>.from(json['options'] as List)
          : null,
      correctAnswer: json['correct_answer'] as String,
      explanation: json['explanation'] as String?,
      difficulty: json['difficulty'] as String? ?? 'Medium',
      paperSource: json['paper_source'] as String?,
      marks: json['marks'] as int? ?? 1,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topic_id': topicId,
      'question_text': questionText,
      'question_type': questionType.toJson(),
      'options': options,
      'correct_answer': correctAnswer,
      'explanation': explanation,
      'difficulty': difficulty,
      'paper_source': paperSource,
      'marks': marks,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id, topicId, questionText, questionType, options, 
    correctAnswer, explanation, difficulty, paperSource, marks, createdAt
  ];
}

