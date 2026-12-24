import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/notifications_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/app_user.dart';
import 'goals_screen.dart';
import 'operation_form_screen.dart';
import 'operations_screen.dart';
import 'overview_screen.dart';
import 'profile_screen.dart';

/// Нижняя панель и вкладки. IndexedStack держит все вкладки в памяти,
/// поэтому прокрутка и выбранный месяц не сбрасываются при переключении.
class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.user, super.key});

  final AppUser user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  /// Место кнопки «+» в панели. Это не вкладка: она открывает форму.
  static const _addPosition = 2;

  void _onSelected(int position) {
    if (position == _addPosition) {
      openOperationForm(context, widget.user.uid);
      return;
    }
    setState(() => _index = position > _addPosition ? position - 1 : position);
  }

  /// Нажали на уведомление: закрываем открытые формы и показываем вкладку.
  void _onTabRequest(BuildContext context, NotificationsState state) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _index = state.tabRequest!.tab.index);
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<NotificationsCubit, NotificationsState>(
        listenWhen: (before, after) => before.tabRequest != after.tabRequest,
        listener: _onTabRequest,
        child: _buildTabs(context),
      );

  Widget _buildTabs(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).floatingActionButtonTheme;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        // Порядок тот же, что в AppTab.
        children: [
          const OverviewScreen(),
          OperationsScreen(user: widget.user),
          const GoalsScreen(),
          ProfileScreen(user: widget.user),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index < _addPosition ? _index : _index + 1,
        onDestinationSelected: _onSelected,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline),
            label: l10n.tabOverview,
          ),
          NavigationDestination(
            icon: const Icon(Icons.swap_vert),
            label: l10n.tabOperations,
          ),
          NavigationDestination(
            icon: CircleAvatar(
              backgroundColor: colors.backgroundColor,
              foregroundColor: colors.foregroundColor,
              child: const Icon(Icons.add),
            ),
            label: l10n.add,
            tooltip: l10n.addOperation,
          ),
          NavigationDestination(
            icon: const Icon(Icons.flag_outlined),
            label: l10n.tabGoals,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            label: l10n.tabProfile,
          ),
        ],
      ),
    );
  }
}
