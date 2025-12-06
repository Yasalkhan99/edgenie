import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/quiz_repository.dart';
import '../../data/repositories/progress_repository.dart';
import 'quiz_event.dart';
import 'quiz_state.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  final QuizRepository quizRepository;
  final ProgressRepository progressRepository;
  StreamSubscription? _attemptSubscription;

  QuizBloc({
    required this.quizRepository,
    required this.progressRepository,
  }) : super(QuizInitial()) {
    on<QuizGenerate>(_onQuizGenerate);
    on<QuizStart>(_onQuizStart);
    on<QuizAnswerSubmit>(_onAnswerSubmit);
    on<QuizNextQuestion>(_onNextQuestion);
    on<QuizComplete>(_onQuizComplete);
    on<QuizLoadAttempt>(_onLoadAttempt);
    on<QuizWatchAttempt>(_onWatchAttempt);
    on<QuizAttemptUpdated>(_onAttemptUpdated);
  }

  Future<void> _onQuizGenerate(
    QuizGenerate event,
    Emitter<QuizState> emit,
  ) async {
    print('🔄 QuizBloc: Generating quiz for topic: ${event.topicId}, questions: ${event.numberOfQuestions}, difficulty: ${event.difficulty}');
    emit(QuizLoading());
    try {
      final quiz = await quizRepository.generateQuiz(
        topicId: event.topicId,
        numberOfQuestions: event.numberOfQuestions,
        difficulty: event.difficulty,
      );
      print('✅ QuizBloc: Quiz generated successfully');
      print('   - Quiz ID: ${quiz.id}');
      print('   - Total questions in quiz: ${quiz.questions.length}');
      print('   - User ID: ${quiz.userId}');
      print('   - Topic ID: ${quiz.topicId}');

      if (quiz.questions.isEmpty) {
        print('⚠️ QuizBloc: WARNING - Quiz has no questions!');
        emit(QuizError('No questions available for this topic. Please check if questions have been added to the database.'));
      } else {
        emit(QuizGenerated(quiz));
      }
    } catch (e) {
      print('❌ QuizBloc: Error generating quiz: $e');
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onQuizStart(
    QuizStart event,
    Emitter<QuizState> emit,
  ) async {
    if (state is! QuizGenerated) return;

    final quiz = (state as QuizGenerated).quiz;
    
    try {
      final attemptId = await quizRepository.startQuizAttempt(
        event.quizId,
        event.totalQuestions,
      );

      emit(QuizInProgress(
        quiz: quiz,
        attemptId: attemptId,
        currentQuestionIndex: 0,
        userAnswers: {},
        correctCount: 0,
      ));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onAnswerSubmit(
    QuizAnswerSubmit event,
    Emitter<QuizState> emit,
  ) async {
    if (state is! QuizInProgress) return;

    final currentState = state as QuizInProgress;
    
    try {
      // Submit answer to Supabase
      await quizRepository.submitAnswer(
        attemptId: currentState.attemptId,
        questionId: event.questionId,
        answer: event.answer,
        isCorrect: event.isCorrect,
      );

      // Update local state
      final updatedAnswers = Map<String, String>.from(currentState.userAnswers);
      updatedAnswers[event.questionId] = event.answer;

      final newCorrectCount = event.isCorrect 
          ? currentState.correctCount + 1 
          : currentState.correctCount;

      emit(QuizInProgress(
        quiz: currentState.quiz,
        attemptId: currentState.attemptId,
        currentQuestionIndex: currentState.currentQuestionIndex,
        userAnswers: updatedAnswers,
        correctCount: newCorrectCount,
      ));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  void _onNextQuestion(
    QuizNextQuestion event,
    Emitter<QuizState> emit,
  ) {
    if (state is! QuizInProgress) return;

    final currentState = state as QuizInProgress;

    if (!currentState.isLastQuestion) {
      emit(QuizInProgress(
        quiz: currentState.quiz,
        attemptId: currentState.attemptId,
        currentQuestionIndex: currentState.currentQuestionIndex + 1,
        userAnswers: currentState.userAnswers,
        correctCount: currentState.correctCount,
      ));
    }
  }

  Future<void> _onQuizComplete(
    QuizComplete event,
    Emitter<QuizState> emit,
  ) async {
    if (state is! QuizInProgress) return;

    final currentState = state as QuizInProgress;
    
    emit(QuizLoading());
    
    try {
      // Complete quiz in Supabase
      final attempt = await quizRepository.completeQuiz(
        currentState.attemptId,
        event.timeTaken,
      );

      // Update user progress
      if (currentState.quiz.topicId != null) {
        // Get subject ID from topic
        final topics = await quizRepository.getTopicsBySubject('');
        final topic = topics.firstWhere(
          (t) => t.id == currentState.quiz.topicId,
          orElse: () => topics.first,
        );

        await progressRepository.updateProgress(
          userId: currentState.quiz.userId,
          topicId: currentState.quiz.topicId!,
          subjectId: topic.subjectId,
          correctAnswers: currentState.correctCount,
          totalQuestions: currentState.totalQuestions,
        );
      }

      emit(QuizCompleted(
        quiz: currentState.quiz,
        attempt: attempt,
        correctAnswers: currentState.correctCount,
        totalQuestions: currentState.totalQuestions,
        score: attempt.score,
        timeTaken: event.timeTaken,
      ));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onLoadAttempt(
    QuizLoadAttempt event,
    Emitter<QuizState> emit,
  ) async {
    emit(QuizLoading());
    try {
      final attempt = await quizRepository.getQuizAttempt(event.attemptId);
      print('✅ QuizBloc: Loaded attempt ${attempt.id} for quiz ${attempt.quizId}');

      // Get the quiz data
      final quiz = await quizRepository.getQuiz(attempt.quizId);
      print('✅ QuizBloc: Loaded quiz ${quiz.id} with ${quiz.questions.length} questions');

      // Now watch for updates
      add(QuizWatchAttempt(event.attemptId));

      emit(QuizInProgress(
        quiz: quiz,
        attemptId: attempt.id,
        currentQuestionIndex: 0, // Start from first question
        userAnswers: (attempt.answers ?? {}).cast<String, String>(),
        correctCount: 0, // Will be calculated from answers
      ));

    } catch (e) {
      print('❌ QuizBloc: Error loading attempt: $e');
      emit(QuizError('Failed to load quiz attempt: $e'));
    }
  }

  Future<void> _onWatchAttempt(
    QuizWatchAttempt event,
    Emitter<QuizState> emit,
  ) async {
    await _attemptSubscription?.cancel();

    _attemptSubscription = quizRepository
        .watchQuizAttempt(event.attemptId)
        .listen((attempt) {
      add(QuizAttemptUpdated(attempt));
    });
  }

  void _onAttemptUpdated(
    QuizAttemptUpdated event,
    Emitter<QuizState> emit,
  ) {
    // Handle real-time updates if needed
  }

  @override
  Future<void> close() {
    _attemptSubscription?.cancel();
    return super.close();
  }
}

