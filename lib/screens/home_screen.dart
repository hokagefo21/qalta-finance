import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/app_user.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const OverviewScreen(),
          OperationsScreen(user: widget.user),
          ProfileScreen(user: widget.user),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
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
            icon: const Icon(Icons.person_outline),
            label: l10n.tabProfile,
          ),
        ],
      ),
    );
  }
}
