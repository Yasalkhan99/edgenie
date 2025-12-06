import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/config/supabase_config.dart';
import 'theme_provider.dart';
import 'analytics_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('🚀 Starting EdGenie - Simple Version');
  await SupabaseConfig.initialize();
  print('✅ Supabase initialized');
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const EdGenieSimpleApp(),
    ),
  );
}

class EdGenieSimpleApp extends StatelessWidget {
  const EdGenieSimpleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      title: 'EdGenie',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      home: const AuthCheck(),
    );
  }
}

// Auth Check - Shows login or subjects based on auth status
class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  void _checkAuth() {
    final user = SupabaseConfig.client.auth.currentUser;
    print('👤 Current user: ${user?.email ?? "Not logged in"}');
    
    if (user != null) {
      // Already logged in, go to subjects
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SubjectsPage()),
        );
      });
    } else {
      // Not logged in, show login
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

// Login Page
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isSignUp = false;

  Future<void> _handleAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError('Please enter email and password');
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isSignUp) {
        print('📝 Signing up: $email');
        await SupabaseConfig.client.auth.signUp(
          email: email,
          password: password,
        );
        _showSuccess('Account created! Please login.');
        setState(() => _isSignUp = false);
      } else {
        print('🔑 Logging in: $email');
        await SupabaseConfig.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
        print('✅ Login successful');
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const SubjectsPage()),
          );
        }
      }
    } catch (e) {
      print('❌ Auth error: $e');
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade400, Colors.blue.shade800],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo
                      Image.asset(
                        'assets/images/freepik__plain-blank-edgenie-logo-clean-modern-wordmark-wit__38192.png',
                        height: 120,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _isSignUp ? 'Create Account' : 'Welcome Back',
                        style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 32),
                      
                      // Email field
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Password field
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Login/SignUp button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleAuth,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  _isSignUp ? 'Sign Up' : 'Login',
                                  style: const TextStyle(fontSize: 16, color: Colors.white),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Toggle Sign Up / Login
                      TextButton(
                        onPressed: () {
                          setState(() => _isSignUp = !_isSignUp);
                        },
                        child: Text(
                          _isSignUp
                              ? 'Already have an account? Login'
                              : 'Don\'t have an account? Sign Up',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}


class SubjectsPage extends StatefulWidget {
  const SubjectsPage({super.key});

  @override
  State<SubjectsPage> createState() => _SubjectsPageState();
}

class _SubjectsPageState extends State<SubjectsPage> {
  List<Map<String, dynamic>> subjects = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _saveProgress(); // Track daily activity
  }

  Future<void> _loadSubjects() async {
    try {
      print('📚 Loading subjects...');
      final response = await SupabaseConfig.client
          .from('subjects')
          .select()
          .order('code'); // Show all subjects
      
      print('✅ Got ${(response as List).length} subjects');
      setState(() {
        subjects = List<Map<String, dynamic>>.from(response);
        loading = false;
      });
    } catch (e) {
      print('❌ Error: $e');
      setState(() => loading = false);
    }
  }

  Future<void> _logout() async {
    await SupabaseConfig.client.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  Future<void> _saveProgress() async {
    // Save daily streak
    final user = SupabaseConfig.client.auth.currentUser;
    if (user == null) return;

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      
      // Check if user logged in today
      final streakResponse = await SupabaseConfig.client
          .from('daily_streaks')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (streakResponse == null) {
        // First time - create streak
        await SupabaseConfig.client.from('daily_streaks').insert({
          'user_id': user.id,
          'current_streak': 1,
          'longest_streak': 1,
          'last_activity_date': today,
        });
      } else {
        final lastActivity = streakResponse['last_activity_date'];
        if (lastActivity != today) {
          final yesterday = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().split('T')[0];
          final currentStreak = streakResponse['current_streak'] ?? 0;
          final longestStreak = streakResponse['longest_streak'] ?? 0;
          
          int newStreak;
          if (lastActivity == yesterday) {
            // Consecutive day
            newStreak = currentStreak + 1;
          } else {
            // Streak broken
            newStreak = 1;
          }

          await SupabaseConfig.client
              .from('daily_streaks')
              .update({
            'current_streak': newStreak,
            'longest_streak': newStreak > longestStreak ? newStreak : longestStreak,
            'last_activity_date': today,
          }).eq('user_id', user.id);
        }
      }
    } catch (e) {
      print('❌ Error saving streak: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EdGenie - Subjects'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            tooltip: 'Analytics',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                final subject = subjects[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.book, size: 40, color: Colors.blue),
                    title: Text(
                      subject['name'],
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Code: ${subject['code']}'),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TopicsPage(
                            subjectId: subject['id'],
                            subjectName: subject['name'],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class TopicsPage extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const TopicsPage({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  State<TopicsPage> createState() => _TopicsPageState();
}

class _TopicsPageState extends State<TopicsPage> {
  List<Map<String, dynamic>> topics = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadTopics();
  }

  Future<void> _loadTopics() async {
    try {
      print('📝 Loading topics for ${widget.subjectId}...');
      final response = await SupabaseConfig.client
          .from('topics')
          .select()
          .eq('subject_id', widget.subjectId)
          .order('name');
      
      print('✅ Got ${(response as List).length} topics');
      setState(() {
        topics = List<Map<String, dynamic>>.from(response);
        loading = false;
      });
    } catch (e) {
      print('❌ Error: $e');
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subjectName),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topic = topics[index];
                final questionCount = topic['total_questions'] ?? 0;
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      topic['name'],
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('$questionCount questions'),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () {
                      print('🎯 Opening ${topic['name']} (${topic['id']})');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuestionsPage(
                            topicId: topic['id'],
                            topicName: topic['name'],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class QuestionsPage extends StatefulWidget {
  final String topicId;
  final String topicName;

  const QuestionsPage({
    super.key,
    required this.topicId,
    required this.topicName,
  });

  @override
  State<QuestionsPage> createState() => _QuestionsPageState();
}

class _QuestionsPageState extends State<QuestionsPage> {
  List<Map<String, dynamic>> questions = [];
  bool loading = true;
  int currentQuestionIndex = 0;
  String? selectedAnswer;
  bool showResult = false;
  int correctCount = 0;
  int attemptedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      print('❓ Loading questions for ${widget.topicId}...');
      final response = await SupabaseConfig.client
          .from('questions')
          .select()
          .eq('topic_id', widget.topicId)
          .order('created_at');
      
      print('✅ Got ${(response as List).length} questions');
      setState(() {
        questions = List<Map<String, dynamic>>.from(response);
        loading = false;
      });
    } catch (e) {
      print('❌ Error: $e');
      setState(() => loading = false);
    }
  }

  void _submitAnswer() {
    if (selectedAnswer == null) return;

    setState(() {
      showResult = true;
      attemptedCount++;
      final correctAnswer = questions[currentQuestionIndex]['correct_answer'];
      if (selectedAnswer == correctAnswer) {
        correctCount++;
      }
    });
  }

  void _nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswer = null;
        showResult = false;
      });
    } else {
      _showCompletionDialog();
    }
  }

  void _previousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() {
        currentQuestionIndex--;
        selectedAnswer = null;
        showResult = false;
      });
    }
  }

  Future<void> _saveQuizProgress() async {
    final user = SupabaseConfig.client.auth.currentUser;
    if (user == null) return;

    try {
      // Save quiz result
      await SupabaseConfig.client.from('quizzes').insert({
        'user_id': user.id,
        'topic_id': widget.topicId,
        'total_questions': questions.length,
        'correct_answers': correctCount,
        'score': (correctCount / attemptedCount * 100).toInt(),
        'time_taken': 0,
      });

      // Update user progress
      final existingProgress = await SupabaseConfig.client
          .from('user_progress')
          .select()
          .eq('user_id', user.id)
          .eq('topic_id', widget.topicId)
          .maybeSingle();

      if (existingProgress != null) {
        await SupabaseConfig.client.from('user_progress').update({
          'correct_count': (existingProgress['correct_count'] ?? 0) + correctCount,
          'total_attempts': (existingProgress['total_attempts'] ?? 0) + attemptedCount,
        }).eq('user_id', user.id).eq('topic_id', widget.topicId);
      } else {
        await SupabaseConfig.client.from('user_progress').insert({
          'user_id': user.id,
          'topic_id': widget.topicId,
          'correct_count': correctCount,
          'total_attempts': attemptedCount,
        });
      }

      print('✅ Progress saved');
    } catch (e) {
      print('❌ Error saving progress: $e');
    }
  }

  void _showCompletionDialog() {
    final percentage = attemptedCount > 0 ? (correctCount / attemptedCount * 100) : 0;
    
    // Save progress to database
    _saveQuizProgress();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber, size: 32),
            SizedBox(width: 8),
            Text('Quiz Completed!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📊 Total Questions: ${questions.length}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('✅ Attempted: $attemptedCount', style: const TextStyle(fontSize: 16)),
            Text('✔️ Correct: $correctCount', style: const TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold)),
            Text('❌ Wrong: ${attemptedCount - correctCount}', style: const TextStyle(fontSize: 16, color: Colors.red)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.amber),
                  const SizedBox(width: 8),
                  Text(
                    'Score: ${percentage.toStringAsFixed(1)}%',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Back to Topics'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                currentQuestionIndex = 0;
                selectedAnswer = null;
                showResult = false;
                correctCount = 0;
                attemptedCount = 0;
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Restart Quiz', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.topicName),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.topicName),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text('No questions found')),
      );
    }

    final currentQuestion = questions[currentQuestionIndex];
    final options = currentQuestion['options'] as List?;
    final correctAnswer = currentQuestion['correct_answer'] as String;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topicName),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${currentQuestionIndex + 1}/${questions.length}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Score bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade50, Colors.blue.shade100],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('Correct', correctCount, Colors.green),
                _buildStatCard('Attempted', attemptedCount, Colors.blue),
                _buildStatCard('Remaining', questions.length - currentQuestionIndex - 1, Colors.orange),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Q${currentQuestionIndex + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getDifficultyColor(currentQuestion['difficulty'] ?? 'Medium'),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  currentQuestion['difficulty'] ?? 'Medium',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            currentQuestion['question_text'] ?? '',
                            style: const TextStyle(fontSize: 18, height: 1.6, fontWeight: FontWeight.w500),
                          ),
                          if (currentQuestion['paper_source'] != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              '📄 Paper: ${currentQuestion['paper_source']}',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Options
                  if (options != null && options.isNotEmpty) ...[
                    const Text(
                      'Select your answer:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    ...options.asMap().entries.map((entry) {
                      final index = entry.key;
                      final option = entry.value.toString();
                      final letter = String.fromCharCode(65 + index);
                      final isSelected = selectedAnswer == option;
                      final isCorrect = option == correctAnswer;
                      
                      Color? cardColor;
                      Color borderColor = Colors.grey.shade300;
                      IconData? icon;
                      
                      if (showResult) {
                        if (isCorrect) {
                          cardColor = Colors.green.shade50;
                          borderColor = Colors.green;
                          icon = Icons.check_circle;
                        } else if (isSelected) {
                          cardColor = Colors.red.shade50;
                          borderColor = Colors.red;
                          icon = Icons.cancel;
                        }
                      } else if (isSelected) {
                        cardColor = Colors.blue.shade50;
                        borderColor = Colors.blue;
                        icon = Icons.radio_button_checked;
                      }

                      return GestureDetector(
                        onTap: showResult ? null : () {
                          setState(() {
                            selectedAnswer = option;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cardColor ?? Colors.white,
                            border: Border.all(color: borderColor, width: 2),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              if (isSelected && !showResult)
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.3),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: showResult && isCorrect
                                      ? Colors.green
                                      : showResult && isSelected
                                          ? Colors.red
                                          : isSelected
                                              ? Colors.blue
                                              : Colors.grey.shade200,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    letter,
                                    style: TextStyle(
                                      color: (showResult && (isCorrect || isSelected)) || isSelected
                                          ? Colors.white
                                          : Colors.black87,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  option,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (icon != null)
                                Icon(
                                  icon,
                                  color: showResult && isCorrect
                                      ? Colors.green
                                      : showResult && isSelected
                                          ? Colors.red
                                          : Colors.blue,
                                  size: 28,
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                  
                  // Explanation (after submission)
                  if (showResult && currentQuestion['explanation'] != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      color: Colors.blue.shade50,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.lightbulb, color: Colors.amber, size: 24),
                                SizedBox(width: 8),
                                Text(
                                  'Explanation',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currentQuestion['explanation'],
                              style: const TextStyle(fontSize: 14, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          // Bottom buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Previous button
                  if (currentQuestionIndex > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _previousQuestion,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Previous'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  if (currentQuestionIndex > 0) const SizedBox(width: 8),
                  
                  // Submit or Next button
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: showResult 
                          ? _nextQuestion 
                          : (selectedAnswer != null ? _submitAnswer : null),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: showResult ? Colors.blue : Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        showResult
                            ? (currentQuestionIndex == questions.length - 1 ? '🏁 Finish Quiz' : 'Next Question →')
                            : 'Submit Answer ✓',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
          ),
        ),
      ],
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


