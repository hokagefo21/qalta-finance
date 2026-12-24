import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'cubit/accounts_cubit.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/goals_cubit.dart';
import 'cubit/notifications_cubit.dart';
import 'cubit/operations_cubit.dart';
import 'cubit/profile_cubit.dart';
import 'cubit/rates_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'l10n/app_localizations.dart';
import 'repositories/accounts_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/goals_repository.dart';
import 'repositories/notifications_repository.dart';
import 'repositories/operations_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/rates_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/statement_repository.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'utils/app_config.dart';
import 'utils/theme.dart';

/// Репозитории приходят снаружи: в тестах сюда передаются подделки.
class FinanceApp extends StatelessWidget {
  const FinanceApp({
    required this.auth,
    required this.accounts,
    required this.operations,
    required this.goals,
    required this.profile,
    required this.rates,
    required this.notifications,
    required this.settings,
    required this.statements,
    super.key,
  });

  final AuthRepository auth;
  final AccountsRepository accounts;
  final OperationsRepository operations;
  final GoalsRepository goals;
  final ProfileRepository profile;
  final RatesRepository rates;
  final NotificationsRepository notifications;
  final SettingsRepository settings;
  final StatementRepository statements;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: auth),
      RepositoryProvider.value(value: accounts),
      RepositoryProvider.value(value: operations),
      RepositoryProvider.value(value: goals),
      RepositoryProvider.value(value: profile),
      RepositoryProvider.value(value: rates),
      RepositoryProvider.value(value: notifications),
      RepositoryProvider.value(value: settings),
      RepositoryProvider.value(value: statements),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SettingsCubit(settings)),
        BlocProvider(create: (_) => AuthCubit(auth)),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) => MaterialApp(
          title: appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: state.themeMode,
          locale: state.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const _AuthGate(),
        ),
      ),
    ),
  );
}

/// Сначала анимация логотипа, затем вход или главный экран.
class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _splashFinished = false;

  @override
  Widget build(BuildContext context) => ColoredBox(
    // Во время смены оба экрана полупрозрачны. Без зелёного фона под ними
    // в тёмной теме мелькает почти чёрный кадр.
    color: AppTheme.brand,
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _splashFinished
          ? const _SessionScreen()
          : SplashScreen(
              onFinished: () => setState(() => _splashFinished = true),
            ),
    ),
  );
}

/// Показывает вход или главный экран в зависимости от сессии.
class _SessionScreen extends StatelessWidget {
  const _SessionScreen();

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) => switch (state) {
      AuthUnknown() => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      SignedOut() => const AuthScreen(),
      // Кубиты с данными живут только пока пользователь вошёл. Ключ по uid
      // не даёт показать новому пользователю данные прежнего.
      SignedIn(:final user) => MultiBlocProvider(
        key: ValueKey(user.uid),
        providers: [
          BlocProvider(
            create: (context) =>
                AccountsCubit(context.read<AccountsRepository>(), user.uid),
          ),
          BlocProvider(
            create: (context) => OperationsCubit(
              context.read<OperationsRepository>(),
              context.read<SettingsRepository>(),
              user.uid,
            ),
          ),
          BlocProvider(
            create: (context) =>
                GoalsCubit(context.read<GoalsRepository>(), user.uid),
          ),
          BlocProvider(
            create: (context) =>
                ProfileCubit(context.read<ProfileRepository>(), user.uid),
          ),
          BlocProvider(
            create: (context) => RatesCubit(context.read<RatesRepository>()),
          ),
          BlocProvider(
            create: (context) => NotificationsCubit(
              context.read<NotificationsRepository>(),
              user.uid,
            ),
          ),
        ],
        child: HomeScreen(user: user),
      ),
    },
  );
}
