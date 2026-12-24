import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/app_user.dart';
import '../utils/app_error.dart';

/// Email, язык, тема и выход.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.user, super.key});

  final AppUser user;

  /// Язык подписан на самом себе, чтобы его можно было найти всегда.
  static const _languages = {'kk': 'Қазақша', 'ru': 'Русский', 'en': 'English'};

  Future<void> _signOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<AuthCubit>().signOut();
    if (error == null) return;
    messenger.showSnackBar(SnackBar(content: Text(error.text(l10n))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProfile)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(user.email),
            ),
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            initialValue: settings.state.locale.languageCode,
            decoration: InputDecoration(labelText: l10n.language),
            items: [
              for (final MapEntry(key: code, value: name) in _languages.entries)
                DropdownMenuItem(value: code, child: Text(name)),
            ],
            onChanged: (code) => settings.setLocale(Locale(code!)),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ThemeMode>(
            initialValue: settings.state.themeMode,
            decoration: InputDecoration(labelText: l10n.theme),
            items: [
              DropdownMenuItem(
                value: ThemeMode.system,
                child: Text(l10n.themeSystem),
              ),
              DropdownMenuItem(
                value: ThemeMode.light,
                child: Text(l10n.themeLight),
              ),
              DropdownMenuItem(
                value: ThemeMode.dark,
                child: Text(l10n.themeDark),
              ),
            ],
            onChanged: (mode) => settings.setThemeMode(mode!),
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout),
            label: Text(l10n.signOut),
          ),
        ],
      ),
    );
  }
}
