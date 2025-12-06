import 'package:equatable/equatable.dart';
import '../../data/models/subject_model.dart';
import '../../data/models/topic_model.dart';

abstract class SubjectState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SubjectInitial extends SubjectState {}

class SubjectLoading extends SubjectState {}

class SubjectLoaded extends SubjectState {
  final List<Subject> subjects;
  final String? selectedSubjectId;

  SubjectLoaded(this.subjects, {this.selectedSubjectId});

  @override
  List<Object?> get props => [subjects, selectedSubjectId];
}

class SubjectTopicsLoaded extends SubjectState {
  final String subjectId;
  final List<Topic> topics;
  final String? selectedTopicId;

  SubjectTopicsLoaded(
    this.subjectId,
    this.topics, {
    this.selectedTopicId,
  });

  @override
  List<Object?> get props => [subjectId, topics, selectedTopicId];
}

class SubjectError extends SubjectState {
  final String message;

  SubjectError(this.message);

  @override
  List<Object?> get props => [message];
}

