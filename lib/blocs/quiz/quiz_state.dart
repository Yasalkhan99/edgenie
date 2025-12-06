import 'package:equatable/equatable.dart';
import '../../data/models/question_model.dart';
import '../../data/models/quiz_model.dart';

abstract class QuizState extends Equatable {
  @override
  List<Object?> get props => [];
}

class QuizInitial extends QuizState {}

class QuizLoading extends QuizState {}

class QuizGenerated extends QuizState {
  final Quiz quiz;

  QuizGenerated(this.quiz);

  @override
  List<Object?> get props => [quiz];
}

class QuizInProgress extends QuizState {
  final Quiz quiz;
  final String attemptId;
  final int currentQuestionIndex;
  final Map<String, String> userAnswers;
  final int correctCount;

  QuizInProgress({
    required this.quiz,
    required this.attemptId,
    required this.currentQuestionIndex,
    required this.userAnswers,
    required this.correctCount,
  });

  Question get currentQuestion => quiz.questions[currentQuestionIndex];
  bool get isLastQuestion => currentQuestionIndex == quiz.questions.length - 1;
  int get totalQuestions => quiz.questions.length;
  double get progress => (currentQuestionIndex + 1) / totalQuestions;

  @override
  List<Object?> get props => [
    quiz,
    attemptId,
    currentQuestionIndex,
    userAnswers,
    correctCount,
  ];
}

class QuizCompleted extends QuizState {
  final Quiz quiz;
  final QuizAttempt attempt;
  final int correctAnswers;
  final int totalQuestions;
  final int score;
  final int timeTaken;

  QuizCompleted({
    required this.quiz,
    required this.attempt,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.score,
    required this.timeTaken,
  });

  double get accuracy => (correctAnswers / totalQuestions) * 100;

  @override
  List<Object?> get props => [
    quiz,
    attempt,
    correctAnswers,
    totalQuestions,
    score,
    timeTaken,
  ];
}

class QuizError extends QuizState {
  final String message;

  QuizError(this.message);

  @override
  List<Object?> get props => [message];
}

