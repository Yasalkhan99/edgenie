import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/quiz/quiz_bloc.dart';
import '../../blocs/quiz/quiz_state.dart';
import '../../blocs/quiz/quiz_event.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/question_model.dart';

class QuizScreen extends StatefulWidget {
  final String quizId;
  final String attemptId;

  const QuizScreen({
    super.key,
    required this.quizId,
    required this.attemptId,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final DateTime _startTime;
  String? _selectedAnswer;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();

    // Load the quiz attempt
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('🎯 QuizScreen: Loading quiz attempt ${widget.attemptId}');
      context.read<QuizBloc>().add(QuizWatchAttempt(widget.attemptId));
    });
  }

  int _getTimeTaken() {
    return DateTime.now().difference(_startTime).inSeconds;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit Quiz?'),
            content: const Text('Your progress will be lost if you exit now.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Continue Quiz'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                ),
                child: const Text('Exit'),
              ),
            ],
          ),
        );
        return shouldExit ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quiz'),
          automaticallyImplyLeading: false,
        ),
        body: BlocConsumer<QuizBloc, QuizState>(
          listener: (context, state) {
            print('🎯 QuizScreen listener - state: ${state.runtimeType}');
            if (state is QuizCompleted) {
              print('✅ Quiz completed, navigating to results');
              context.go('/results/${widget.attemptId}');
            } else if (state is QuizError) {
              print('❌ Quiz error in listener: ${state.message}');
            } else if (state is QuizInProgress) {
              print('✅ Quiz in progress - Question ${state.currentQuestionIndex + 1}/${state.totalQuestions}');
            } else if (state is QuizLoading) {
              print('⏳ Quiz loading...');
            } else {
              print('❓ Unknown state: ${state.runtimeType}');
            }
          },
          builder: (context, state) {
            print('🎯 QuizScreen state: ${state.runtimeType}');

            if (state is QuizLoading) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Loading quiz...'),
                  ],
                ),
              );
            }

            if (state is QuizError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                    const SizedBox(height: 16),
                    const Text(
                      'Failed to load quiz',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => context.go('/dashboard'),
                      child: const Text('Back to Dashboard'),
                    ),
                  ],
                ),
              );
            }

            if (state is QuizInProgress) {
              return Column(
                children: [
                  // Progress bar
                  LinearProgressIndicator(
                    value: state.progress,
                    backgroundColor: Colors.grey[200],
                    valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                  ),
                  
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Question counter
                          Text(
                            'Question ${state.currentQuestionIndex + 1} of ${state.totalQuestions}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Question text
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.currentQuestion.questionText,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      height: 1.5,
                                    ),
                                  ),
                                  if (state.currentQuestion.paperSource != null) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      'Source: ${state.currentQuestion.paperSource}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Options
                          if (state.currentQuestion.questionType == QuestionType.mcq &&
                              state.currentQuestion.options != null)
                            Expanded(
                              child: ListView.builder(
                                itemCount: state.currentQuestion.options!.length,
                                itemBuilder: (context, index) {
                                  final option = state.currentQuestion.options![index];
                                  return _OptionCard(
                                    option: option,
                                    isSelected: _selectedAnswer == option,
                                    onTap: () {
                                      setState(() {
                                        _selectedAnswer = option;
                                      });
                                    },
                                  );
                                },
                              ),
                            ),
                          
                          const SizedBox(height: 16),
                          
                          // Submit button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _selectedAnswer == null
                                  ? null
                                  : () => _submitAnswer(context, state),
                              child: Text(
                                state.isLastQuestion ? 'Finish Quiz' : 'Next Question',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            // Default/Unknown state - show debug info
            print('⚠️ QuizScreen: Unhandled state ${state.runtimeType}');
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('State: ${state.runtimeType}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/dashboard'),
                    child: const Text('Back'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _submitAnswer(BuildContext context, QuizInProgress state) {
    if (_selectedAnswer == null) return;

    final isCorrect = _selectedAnswer == state.currentQuestion.correctAnswer;

    context.read<QuizBloc>().add(QuizAnswerSubmit(
      questionId: state.currentQuestion.id,
      answer: _selectedAnswer!,
      isCorrect: isCorrect,
    ));

    if (state.isLastQuestion) {
      // Complete quiz
      final timeTaken = _getTimeTaken();
      context.read<QuizBloc>().add(QuizComplete(timeTaken));
    } else {
      // Move to next question
      setState(() {
        _selectedAnswer = null;
      });
      context.read<QuizBloc>().add(QuizNextQuestion());
    }
  }
}

class _OptionCard extends StatelessWidget {
  final String option;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AppTheme.primaryColor : Colors.grey,
                    width: 2,
                  ),
                  color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

