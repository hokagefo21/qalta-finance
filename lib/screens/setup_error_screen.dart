import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../utils/theme.dart';
import '../widgets/state_view.dart';

/// Показывается, если проект собран без настроек Firebase.
class SetupErrorScreen extends StatelessWidget {
  const SetupErrorScreen({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: StateView(
          icon: Icons.settings_outlined,
          text: AppLocalizations.of(context).errSetup,
        ),
      ),
    ),
  );
}
