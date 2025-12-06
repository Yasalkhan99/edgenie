import 'package:equatable/equatable.dart';

abstract class QuizEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class QuizGenerate extends QuizEvent {
  final String topicId;
  final int numberOfQuestions;
  final String difficulty;

  QuizGenerate({
    required this.topicId,
    required this.numberOfQuestions,
    this.difficulty = 'all',
  });

  @override
  List<Object?> get props => [topicId, numberOfQuestions, difficulty];
}

class QuizStart extends QuizEvent {
  final String quizId;
  final int totalQuestions;

  QuizStart(this.quizId, this.totalQuestions);

  @override
  List<Object?> get props => [quizId, totalQuestions];
}

class QuizAnswerSubmit extends QuizEvent {
  final String questionId;
  final String answer;
  final bool isCorrect;

  QuizAnswerSubmit({
    required this.questionId,
    required this.answer,
    required this.isCorrect,
  });

  @override
  List<Object?> get props => [questionId, answer, isCorrect];
}

class QuizNextQuestion extends QuizEvent {}

class QuizComplete extends QuizEvent {
  final int timeTaken;

  QuizComplete(this.timeTaken);

  @override
  List<Object?> get props => [timeTaken];
}

class QuizLoadAttempt extends QuizEvent {
  final String attemptId;

  QuizLoadAttempt(this.attemptId);

  @override
  List<Object?> get props => [attemptId];
}

class QuizWatchAttempt extends QuizEvent {
  final String attemptId;

  QuizWatchAttempt(this.attemptId);

  @override
  List<Object?> get props => [attemptId];
}

class QuizAttemptUpdated extends QuizEvent {
  final dynamic attemptData;

  QuizAttemptUpdated(this.attemptData);

  @override
  List<Object?> get props => [attemptData];
}

