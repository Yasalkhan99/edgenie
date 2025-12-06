import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/subject/subject_bloc.dart';
import '../../blocs/subject/subject_event.dart';
import '../../blocs/subject/subject_state.dart';
import '../../blocs/quiz/quiz_bloc.dart';
import '../../blocs/quiz/quiz_event.dart';
import '../../blocs/quiz/quiz_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/repositories/quiz_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/services/past_paper_service.dart';
import '../../core/config/supabase_config.dart';

class SubjectsScreen extends StatefulWidget {
  final String? level;

  const SubjectsScreen({super.key, this.level});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final PastPaperService _pastPaperService = PastPaperService();
  final Set<String> _extractingSubjects = {}; // Track which subjects are extracting

  @override
  void initState() {
    super.initState();
    // Load subjects when screen opens
    print('📚 Loading subjects for level: ${widget.level}');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SubjectBloc>().add(SubjectLoadAll(level: widget.level));
      }
    });
  }

  Future<void> _testDatabaseConnection() async {
    print('🧪 Testing database connection...');
    try {
      final result = await SupabaseConfig.client.from('subjects').select('id, name').limit(1);
      print('✅ Database test successful: $result');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Database connection OK')),
      );
    } catch (e) {
      print('❌ Database test failed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Database error: $e')),
      );
    }
  }

  Future<void> _extractQuestionsForSubject(String subjectName) async {
    if (_extractingSubjects.contains(subjectName)) {
      print('⚠️ Already extracting $subjectName, ignoring duplicate request');
      return;
    }

    setState(() {
      _extractingSubjects.add(subjectName);
    });

    try {
      print('🚀 Starting extraction for $subjectName');
      final count = await _pastPaperService.extractQuestionsForSubject(
        subject: subjectName,
        level: widget.level ?? 'O-Level',
        maxQuestions: 50,
      );

      print('✅ Extraction complete: $count questions for $subjectName');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Extracted $count questions for $subjectName'),
            backgroundColor: AppTheme.successColor,
            duration: const Duration(seconds: 3),
          ),
        );

        // Reload subjects to update question counts
        context.read<SubjectBloc>().add(SubjectLoadAll(level: widget.level));
      }
    } catch (e) {
      print('❌ Extraction error for $subjectName: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to extract $subjectName: $e'),
            backgroundColor: AppTheme.errorColor,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _extractingSubjects.remove(subjectName);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.level ?? "All"} Subjects'),
        actions: [
          // IMPORT BUTTON - Big and visible
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              onPressed: () => context.push('/import'),
              icon: const Icon(Icons.file_upload, size: 20),
              label: const Text('Import JSON'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<SubjectBloc, SubjectState>(
        builder: (context, state) {
          if (state is SubjectLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SubjectLoaded) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.subjects.length,
              itemBuilder: (context, index) {
                final subject = state.subjects[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                          child: const Icon(Icons.book, color: AppTheme.primaryColor),
                        ),
                        title: Text(
                          subject.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('Code: ${subject.code}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          context.read<SubjectBloc>().add(SubjectLoadTopics(subject.id));
                          _showTopicsBottomSheet(context, subject.id, subject.name);
                        },
                      ),
                      // REMOVED - Use Import JSON button in app bar instead
                    ],
                  ),
                );
              },
            );
          }

          if (state is SubjectError) {
            return Center(child: Text('Error: ${state.message}'));
          }

          return const SizedBox();
        },
      ),
    );
  }

  void _showTopicsBottomSheet(BuildContext context, String subjectId, String subjectName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (_, controller) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                subjectName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select a topic to practice',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<SubjectBloc, SubjectState>(
                  bloc: context.read<SubjectBloc>(),
                  builder: (blocContext, state) {
                    if (state is SubjectLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is SubjectTopicsLoaded) {
                      return ListView.builder(
                        controller: controller,
                        itemCount: state.topics.length,
                        itemBuilder: (_, index) {
                          final topic = state.topics[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(topic.name),
                              subtitle: Text('${topic.totalQuestions} questions'),
                              trailing: const Icon(Icons.play_arrow),
                              onTap: () {
                                print('🎯 User clicked on topic: ${topic.name} (ID: ${topic.id})');
                                print('   - Total questions shown: ${topic.totalQuestions}');
                                Navigator.pop(bottomSheetContext);
                                // Navigate directly to questions list
                                context.push('/questions/${topic.id}?topicName=${Uri.encodeComponent(topic.name)}');
                              },
                            ),
                          );
                        },
                      );
                    }

                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuizSetupDialog(BuildContext context, String topicId, String topicName, String subjectId) {
    print('🎯 _showQuizSetupDialog called for: $topicName');
    print('   Topic ID: $topicId');
    print('   Subject ID: $subjectId');
    
    int numberOfQuestions = AppConstants.defaultQuizSize;
    String difficulty = 'all';

    try {
      showDialog(
        context: context,
        builder: (dialogContext) {
          print('✅ Dialog builder called');
          return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Quiz Setup'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Topic: $topicName', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('Number of Questions'),
              Slider(
                value: numberOfQuestions.toDouble(),
                min: AppConstants.minQuizSize.toDouble(),
                max: AppConstants.maxQuizSize.toDouble(),
                divisions: 9,
                label: numberOfQuestions.toString(),
                onChanged: (value) {
                  setState(() {
                    numberOfQuestions = value.toInt();
                  });
                },
              ),
              const SizedBox(height: 16),
              const Text('Difficulty'),
              DropdownButton<String>(
                value: difficulty,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All')),
                  DropdownMenuItem(value: 'Easy', child: Text('Easy')),
                  DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                  DropdownMenuItem(value: 'Hard', child: Text('Hard')),
                ],
                onChanged: (value) {
                  setState(() {
                    difficulty = value!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _startQuiz(context, topicId, numberOfQuestions, difficulty);
              },
              child: const Text('Start Quiz'),
            ),
          ],
        ),
      );
      },
      );
    } catch (e) {
      print('❌ Error showing quiz setup dialog: $e');
    }
  }

  void _startQuiz(BuildContext context, String topicId, int numberOfQuestions, String difficulty) {
    print('🚀 Starting quiz for topic ID: $topicId, questions: $numberOfQuestions, difficulty: $difficulty');
  
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => BlocProvider(
        create: (context) => QuizBloc(
          quizRepository: context.read<QuizRepository>(),
          progressRepository: context.read<ProgressRepository>(),
        )..add(QuizGenerate(
          topicId: topicId,
          numberOfQuestions: numberOfQuestions,
          difficulty: difficulty,
        )),
        child: Builder(
          builder: (builderContext) => BlocConsumer<QuizBloc, QuizState>(
            listener: (blocContext, state) {
              print('🎯 Quiz dialog state: ${state.runtimeType}');
              if (state is QuizGenerated) {
                print('✅ Quiz generated successfully: ${state.quiz.id}, questions: ${state.quiz.questions.length}');
                // Start the quiz attempt
                blocContext.read<QuizBloc>().add(QuizStart(state.quiz.id, state.quiz.totalQuestions));
              } else if (state is QuizInProgress) {
                print('🚀 Quiz in progress: ${state.quiz.id}, attempt: ${state.attemptId}');
                print('   Quiz has ${state.quiz.questions.length} questions');
                print('   Current index: ${state.currentQuestionIndex}');
                // Close dialog
                if (Navigator.canPop(dialogContext)) {
                  print('✅ Closing dialog...');
                  Navigator.pop(dialogContext);
                } else {
                  print('⚠️ Cannot pop dialog context');
                }
                // Navigate with proper context check
                print('⏳ Scheduling navigation...');
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  print('📍 Post frame callback triggered');
                  if (builderContext.mounted) {
                    final route = '/quiz/${state.quiz.id}?attemptId=${state.attemptId}';
                    print('📱 Navigating to: $route');
                    try {
                      builderContext.push(route);
                      print('✅ Navigation successful');
                    } catch (e) {
                      print('❌ Navigation error: $e');
                    }
                  } else {
                    print('❌ Context not mounted, cannot navigate');
                  }
                });
              } else if (state is QuizError) {
                print('❌ Quiz error: ${state.message}');
                if (Navigator.canPop(dialogContext)) {
                  Navigator.pop(dialogContext);
                }
                if (builderContext.mounted) {
                  ScaffoldMessenger.of(builderContext).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }
              } else if (state is QuizLoading) {
                print('⏳ Quiz loading...');
              }
            },
            builder: (blocContext, state) {
              return const AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Generating quiz...'),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

