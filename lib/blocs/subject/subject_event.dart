import 'package:equatable/equatable.dart';

abstract class SubjectEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SubjectLoadAll extends SubjectEvent {
  final String? level;

  SubjectLoadAll({this.level});

  @override
  List<Object?> get props => [level];
}

class SubjectLoadTopics extends SubjectEvent {
  final String subjectId;

  SubjectLoadTopics(this.subjectId);

  @override
  List<Object?> get props => [subjectId];
}

class SubjectSelect extends SubjectEvent {
  final String subjectId;

  SubjectSelect(this.subjectId);

  @override
  List<Object?> get props => [subjectId];
}

class TopicSelect extends SubjectEvent {
  final String topicId;

  TopicSelect(this.topicId);

  @override
  List<Object?> get props => [topicId];
}

