import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/progress/progress_bloc.dart';
import '../../blocs/progress/progress_event.dart';
import '../../blocs/progress/progress_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/progress_repository.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final authState = context.read<AuthBloc>().state;
        final userId = (authState as AuthAuthenticated).userId;
        return ProgressBloc(
          progressRepository: context.read<ProgressRepository>(),
        )..add(ProgressLoadOverall(userId));
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Progress'),
        ),
        body: BlocBuilder<ProgressBloc, ProgressState>(
          builder: (context, state) {
            if (state is ProgressLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProgressOverallLoaded) {
              final totalAttempted = state.data['total_attempted'] as int;
              final totalCorrect = state.data['total_correct'] as int;
              final bySubject = state.data['by_subject'] as List;
              
              final accuracy = totalAttempted > 0 
                  ? (totalCorrect / totalAttempted * 100) 
                  : 0.0;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Overall stats card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Text(
                              'Overall Accuracy',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 200,
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 60,
                                  sections: [
                                    PieChartSectionData(
                                      value: totalCorrect.toDouble(),
                                      title: '$totalCorrect',
                                      color: AppTheme.successColor,
                                      radius: 50,
                                      titleStyle: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    PieChartSectionData(
                                      value: (totalAttempted - totalCorrect).toDouble(),
                                      title: '${totalAttempted - totalCorrect}',
                                      color: AppTheme.errorColor,
                                      radius: 50,
                                      titleStyle: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '${accuracy.toStringAsFixed(1)}% Accuracy',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            Text(
                              '$totalCorrect / $totalAttempted questions',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Subject-wise progress
                    const Text(
                      'Progress by Subject',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    ...bySubject.map((item) {
                      final subjectName = item['subjects']?['name'] ?? 'Unknown';
                      final attempted = item['total_attempted'] as int? ?? 0;
                      final correct = item['total_correct'] as int? ?? 0;
                      final subjectAccuracy = item['accuracy'] as num? ?? 0.0;
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    subjectName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${subjectAccuracy.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: subjectAccuracy >= 80 
                                          ? AppTheme.successColor 
                                          : subjectAccuracy >= 60
                                              ? AppTheme.warningColor
                                              : AppTheme.errorColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: subjectAccuracy / 100,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation(
                                  subjectAccuracy >= 80 
                                      ? AppTheme.successColor 
                                      : subjectAccuracy >= 60
                                          ? AppTheme.warningColor
                                          : AppTheme.errorColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$correct correct out of $attempted attempted',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              );
            }

            if (state is ProgressError) {
              return Center(child: Text('Error: ${state.message}'));
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}

