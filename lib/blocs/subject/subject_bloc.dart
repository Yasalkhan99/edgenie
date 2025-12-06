import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/quiz_repository.dart';
import 'subject_event.dart';
import 'subject_state.dart';

class SubjectBloc extends Bloc<SubjectEvent, SubjectState> {
  final QuizRepository quizRepository;

  SubjectBloc({required this.quizRepository}) : super(SubjectInitial()) {
    on<SubjectLoadAll>(_onLoadAll);
    on<SubjectLoadTopics>(_onLoadTopics);
    on<SubjectSelect>(_onSubjectSelect);
    on<TopicSelect>(_onTopicSelect);
  }

  Future<void> _onLoadAll(
    SubjectLoadAll event,
    Emitter<SubjectState> emit,
  ) async {
    print('🔄 SubjectBloc: Loading subjects for level: ${event.level}');
    emit(SubjectLoading());
    try {
      final subjects = await quizRepository.getSubjects(level: event.level);
      print('✅ SubjectBloc: Loaded ${subjects.length} subjects');
      for (var subject in subjects) {
        print('   - ${subject.name} (${subject.code}) - ${subject.level}');
      }
      emit(SubjectLoaded(subjects));
    } catch (e) {
      print('❌ SubjectBloc: Error loading subjects: $e');
      emit(SubjectError(e.toString()));
    }
  }

  Future<void> _onLoadTopics(
    SubjectLoadTopics event,
    Emitter<SubjectState> emit,
  ) async {
    emit(SubjectLoading());
    try {
      final topics = await quizRepository.getTopicsBySubject(event.subjectId);
      emit(SubjectTopicsLoaded(event.subjectId, topics));
    } catch (e) {
      emit(SubjectError(e.toString()));
    }
  }

  void _onSubjectSelect(
    SubjectSelect event,
    Emitter<SubjectState> emit,
  ) {
    if (state is SubjectLoaded) {
      final currentState = state as SubjectLoaded;
      emit(SubjectLoaded(
        currentState.subjects,
        selectedSubjectId: event.subjectId,
      ));
    }
  }

  void _onTopicSelect(
    TopicSelect event,
    Emitter<SubjectState> emit,
  ) {
    if (state is SubjectTopicsLoaded) {
      final currentState = state as SubjectTopicsLoaded;
      emit(SubjectTopicsLoaded(
        currentState.subjectId,
        currentState.topics,
        selectedTopicId: event.topicId,
      ));
    }
  }
}

