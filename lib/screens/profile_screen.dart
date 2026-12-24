import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/data_status.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/app_user.dart';
import '../utils/app_error.dart';
import '../utils/money_format.dart';
import '../widgets/state_view.dart';
import 'profile_dialog.dart';

/// Email, язык, тема и выход.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.user, super.key});

  final AppUser user;

  /// Язык подписан на самом себе, чтобы его можно было найти всегда.
  static const _languages = {'kk': 'Қазақша', 'ru': 'Русский', 'en': 'English'};

  Future<void> _signOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthCubit>();
    // Токен удаляем до выхода: после него нет прав на запись.
    await context.read<NotificationsCubit>().forgetDevice();
    final error = await auth.signOut();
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
          Card(child: _ProfileCard(email: user.email)),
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
          const SizedBox(height: 16),
          const _NotificationsCard(),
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

/// Имя, email и лимит с переходом к правке.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final ProfileState(:status, :profile, :error) = state;
        final limit = profile.monthlyLimit;
        return switch (status) {
          DataStatus.loading => const LinearProgressIndicator(),
          DataStatus.failure => StateView(
            icon: Icons.cloud_off,
            text: error!.text(l10n),
            actionLabel: l10n.retry,
            onAction: context.read<ProfileCubit>().load,
          ),
          DataStatus.success => ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(profile.name.isEmpty ? l10n.nameEmpty : profile.name),
            subtitle: Text(
              '$email\n${limit == 0 ? l10n.limitNone : l10n.limitValue(formatMoney(limit, l10n.localeName))}',
            ),
            isThreeLine: true,
            trailing: IconButton(
              tooltip: l10n.editProfile,
              onPressed: () => showProfileDialog(context),
              icon: const Icon(Icons.edit_outlined),
            ),
          ),
        };
      },
    );
  }
}

/// Состояние уведомлений. Код телефона нужен, чтобы отправить тестовое
/// уведомление из консоли Firebase.
class _NotificationsCard extends StatelessWidget {
  const _NotificationsCard();

  Future<void> _copy(BuildContext context, String token) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = AppLocalizations.of(context).tokenCopied;
    await Clipboard.setData(ClipboardData(text: token));
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) => Card(
        child: ListTile(
          leading: Icon(
            state.isAllowed
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
          ),
          title: Text(l10n.notifications),
          subtitle: Text(
            state.isAllowed ? l10n.notificationsOn : l10n.notificationsOff,
          ),
          trailing: state.token == null
              ? null
              : IconButton(
                  tooltip: l10n.copyToken,
                  onPressed: () => _copy(context, state.token!),
                  icon: const Icon(Icons.copy),
                ),
        ),
      ),
    );
  }
}
