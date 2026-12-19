import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remoteward_feedback/core/di/service_locator.dart';
import 'package:remoteward_feedback/core/theme/app_theme.dart';
import 'package:remoteward_feedback/firebase_options.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_event.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_state.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_bloc.dart';
import 'package:remoteward_feedback/presentation/screens/google_login_screen.dart';
import 'package:remoteward_feedback/presentation/screens/user_details_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await setupServiceLocator();
  runApp(const RemoteWardFeedbackApp());
}

class RemoteWardFeedbackApp extends StatelessWidget {
  const RemoteWardFeedbackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => getIt<AuthBloc>()..add(const AuthCheckRequested()),
        ),
        BlocProvider<FeedbackFormBloc>(
          create: (_) => getIt<FeedbackFormBloc>(),
        ),
        BlocProvider<ExportBloc>(
          create: (_) => getIt<ExportBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'RemoteWard Feedback',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is AuthAuthenticated) {
          return const UserDetailsScreen();
        }
        return const GoogleLoginScreen();
      },
    );
  }
}
