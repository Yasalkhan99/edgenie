import 'package:equatable/equatable.dart';

abstract class ProgressEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProgressWatchRequested extends ProgressEvent {
  final String userId;
  final String? subjectId;

  ProgressWatchRequested(this.userId, {this.subjectId});

  @override
  List<Object?> get props => [userId, subjectId];
}

class ProgressUpdated extends ProgressEvent {
  final dynamic progressData;

  ProgressUpdated(this.progressData);

  @override
  List<Object?> get props => [progressData];
}

class ProgressLoadOverall extends ProgressEvent {
  final String userId;

  ProgressLoadOverall(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ProgressLoadStatistics extends ProgressEvent {
  final String userId;

  ProgressLoadStatistics(this.userId);

  @override
  List<Object?> get props => [userId];
}

