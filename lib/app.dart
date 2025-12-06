import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/quiz_repository.dart';
import 'data/repositories/progress_repository.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/auth/auth_event.dart';
import 'blocs/auth/auth_state.dart';
import 'blocs/subject/subject_bloc.dart';
import 'blocs/quiz/quiz_bloc.dart';
import 'presentation/splash/splash_screen.dart';
import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/auth/login_screen.dart';
import 'presentation/auth/signup_screen.dart';
import 'presentation/dashboard/dashboard_screen.dart';
import 'presentation/subjects/subjects_screen.dart';
import 'presentation/quiz/quiz_screen.dart';
import 'presentation/questions/questions_list_screen.dart';
import 'presentation/results/results_screen.dart';
import 'presentation/progress/progress_screen.dart';
import 'presentation/profile/profile_screen.dart';
import 'presentation/admin/import_questions_screen.dart';

class EdGenieApp extends StatelessWidget {
  const EdGenieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => QuizRepository()),
        RepositoryProvider(create: (context) => ProgressRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            )..add(AuthCheckRequested()),
          ),
          BlocProvider(
            create: (context) => SubjectBloc(
              quizRepository: context.read<QuizRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => QuizBloc(
              quizRepository: context.read<QuizRepository>(),
              progressRepository: context.read<ProgressRepository>(),
            ),
          ),
        ],
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return MaterialApp.router(
              title: 'EdGenie',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.light,
              routerConfig: _router(state),
            );
          },
        ),
      ),
    );
  }

  GoRouter _router(AuthState authState) {
    return GoRouter(
      initialLocation: '/splash',
      redirect: (context, state) {
        final isAuth = authState is AuthAuthenticated;
        final isOnSplash = state.matchedLocation == '/splash';
        final isOnOnboarding = state.matchedLocation == '/onboarding';
        final isOnAuth = state.matchedLocation == '/login' || 
                         state.matchedLocation == '/signup';

        if (isOnSplash) return null;
        
        if (!isAuth && !isOnAuth && !isOnOnboarding) {
          return '/login';
        }

        if (isAuth && (isOnAuth || isOnOnboarding)) {
          return '/dashboard';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignUpScreen(),
        ),
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/subjects',
          builder: (context, state) {
            final level = state.uri.queryParameters['level'];
            return SubjectsScreen(level: level);
          },
        ),
        GoRoute(
          path: '/questions/:topicId',
          builder: (context, state) {
            final topicId = state.pathParameters['topicId']!;
            final topicName = state.uri.queryParameters['topicName'] ?? 'Questions';
            return QuestionsListScreen(
              topicId: topicId,
              topicName: topicName,
            );
          },
        ),
        GoRoute(
          path: '/quiz/:quizId',
          builder: (context, state) {
            final quizId = state.pathParameters['quizId']!;
            final attemptId = state.uri.queryParameters['attemptId']!;
            return QuizScreen(
              quizId: quizId,
              attemptId: attemptId,
            );
          },
        ),
        GoRoute(
          path: '/results/:attemptId',
          builder: (context, state) {
            final attemptId = state.pathParameters['attemptId']!;
            return ResultsScreen(attemptId: attemptId);
          },
        ),
        GoRoute(
          path: '/progress',
          builder: (context, state) => const ProgressScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/import',
          builder: (context, state) => const ImportQuestionsScreen(),
        ),
      ],
    );
  }
}

