import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:souverainsuite_portal_frontend/theme/app_theme.dart';
import 'package:souverainsuite_portal_frontend/services/keycloak_service.dart';
import 'package:souverainsuite_portal_frontend/services/api_service.dart';
import 'package:souverainsuite_portal_frontend/blocs/auth/auth_bloc.dart';
import 'package:souverainsuite_portal_frontend/blocs/theme/theme_cubit.dart';
import 'package:souverainsuite_portal_frontend/screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const SouverainSuiteApp());
}

class SouverainSuiteApp extends StatelessWidget {
  const SouverainSuiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<KeycloakService>(create: (_) => KeycloakService()),
        RepositoryProvider<ApiService>(create: (_) => ApiService()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              keycloakService: context.read<KeycloakService>(),
              apiService: context.read<ApiService>(),
            ),
          ),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()..loadTheme()),
        ],
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp(
          title: 'SouverainSuite',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
