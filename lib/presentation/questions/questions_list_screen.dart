import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/quiz_repository.dart';
import '../../data/models/question_model.dart';

class QuestionsListScreen extends StatefulWidget {
  final String topicId;
  final String topicName;

  const QuestionsListScreen({
    super.key,
    required this.topicId,
    required this.topicName,
  });

  @override
  State<QuestionsListScreen> createState() => _QuestionsListScreenState();
}

class _QuestionsListScreenState extends State<QuestionsListScreen> {
  List<Question> _questions = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    print('🔍 Loading questions for topic: ${widget.topicId}');
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repo = context.read<QuizRepository>();
      final questions = await repo.getQuestionsByTopic(widget.topicId);
      
      print('✅ Loaded ${questions.length} questions');
      
      if (mounted) {
        setState(() {
          _questions = questions;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error loading questions: $e');
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topicName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading questions...'),
                ],
              ),
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadQuestions,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _questions.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No questions available'),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        // Header with count
                        Container(
                          padding: const EdgeInsets.all(16),
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          child: Row(
                            children: [
                              const Icon(Icons.quiz, color: AppTheme.primaryColor),
                              const SizedBox(width: 12),
                              Text(
                                '${_questions.length} Questions Available',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Questions list
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _questions.length,
                            itemBuilder: (context, index) {
                              final question = _questions[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ExpansionTile(
                                  leading: CircleAvatar(
                                    backgroundColor: _getDifficultyColor(question.difficulty),
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  title: Text(
                                    question.questionText.length > 100
                                        ? '${question.questionText.substring(0, 100)}...'
                                        : question.questionText,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getDifficultyColor(question.difficulty).withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            question.difficulty,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: _getDifficultyColor(question.difficulty),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        if (question.paperSource != null) ...[
                                          const SizedBox(width: 8),
                                          Text(
                                            question.paperSource!,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Full question text
                                          Text(
                                            question.questionText,
                                            style: const TextStyle(fontSize: 15, height: 1.5),
                                          ),
                                          const SizedBox(height: 16),
                                          // Options if MCQ
                                          if (question.questionType == QuestionType.mcq &&
                                              question.options != null) ...[
                                            const Text(
                                              'Options:',
                                              style: TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 8),
                                            ...question.options!.asMap().entries.map((entry) {
                                              final index = entry.key;
                                              final option = entry.value;
                                              final letter = String.fromCharCode(65 + index); // A, B, C, D
                                              final isCorrect = option == question.correctAnswer;
                                              return Container(
                                                margin: const EdgeInsets.only(bottom: 6),
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: isCorrect 
                                                      ? Colors.green.withOpacity(0.1)
                                                      : Colors.grey.withOpacity(0.05),
                                                  border: Border.all(
                                                    color: isCorrect 
                                                        ? Colors.green 
                                                        : Colors.grey.shade300,
                                                  ),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      '$letter)',
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        color: isCorrect ? Colors.green : Colors.black,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Text(
                                                        option,
                                                        style: TextStyle(
                                                          color: isCorrect ? Colors.green.shade800 : Colors.black87,
                                                        ),
                                                      ),
                                                    ),
                                                    if (isCorrect)
                                                      const Icon(Icons.check_circle, color: Colors.green, size: 20),
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                          ],
                                          // Explanation
                                          if (question.explanation != null) ...[
                                            const SizedBox(height: 16),
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      question.explanation!,
                                                      style: const TextStyle(
                                                        color: Colors.blue,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'hard':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }
}

