import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/progress_repository.dart';
import 'progress_event.dart';
import 'progress_state.dart';

class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  final ProgressRepository progressRepository;
  StreamSubscription? _progressSubscription;

  ProgressBloc({required this.progressRepository}) : super(ProgressInitial()) {
    on<ProgressWatchRequested>(_onWatchRequested);
    on<ProgressUpdated>(_onProgressUpdated);
    on<ProgressLoadOverall>(_onLoadOverall);
    on<ProgressLoadStatistics>(_onLoadStatistics);
  }

  Future<void> _onWatchRequested(
    ProgressWatchRequested event,
    Emitter<ProgressState> emit,
  ) async {
    await _progressSubscription?.cancel();

    _progressSubscription = progressRepository
        .watchAllUserProgress(event.userId)
        .listen((progressList) {
      add(ProgressUpdated(progressList));
    });
  }

  void _onProgressUpdated(
    ProgressUpdated event,
    Emitter<ProgressState> emit,
  ) {
    emit(ProgressLoaded(event.progressData));
  }

  Future<void> _onLoadOverall(
    ProgressLoadOverall event,
    Emitter<ProgressState> emit,
  ) async {
    emit(ProgressLoading());
    try {
      final data = await progressRepository.getOverallProgress(event.userId);
      emit(ProgressOverallLoaded(data));
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }

  Future<void> _onLoadStatistics(
    ProgressLoadStatistics event,
    Emitter<ProgressState> emit,
  ) async {
    emit(ProgressLoading());
    try {
      final stats = await progressRepository.getStatistics(event.userId);
      emit(ProgressStatisticsLoaded(
        totalAttempted: stats['total_attempted'],
        totalCorrect: stats['total_correct'],
        accuracy: stats['accuracy'],
        currentStreak: stats['current_streak'],
        totalPoints: stats['total_points'],
      ));
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _progressSubscription?.cancel();
    return super.close();
  }
}

