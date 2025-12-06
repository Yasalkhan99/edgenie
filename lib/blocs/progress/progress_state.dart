import 'package:equatable/equatable.dart';
import '../../data/models/user_progress_model.dart';

abstract class ProgressState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProgressInitial extends ProgressState {}

class ProgressLoading extends ProgressState {}

class ProgressLoaded extends ProgressState {
  final List<UserProgress> progressList;

  ProgressLoaded(this.progressList);

  @override
  List<Object?> get props => [progressList];
}

class ProgressStatisticsLoaded extends ProgressState {
  final int totalAttempted;
  final int totalCorrect;
  final double accuracy;
  final int currentStreak;
  final int totalPoints;

  ProgressStatisticsLoaded({
    required this.totalAttempted,
    required this.totalCorrect,
    required this.accuracy,
    required this.currentStreak,
    required this.totalPoints,
  });

  @override
  List<Object?> get props => [
    totalAttempted,
    totalCorrect,
    accuracy,
    currentStreak,
    totalPoints,
  ];
}

class ProgressOverallLoaded extends ProgressState {
  final Map<String, dynamic> data;

  ProgressOverallLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

class ProgressError extends ProgressState {
  final String message;

  ProgressError(this.message);

  @override
  List<Object?> get props => [message];
}

