import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Название месяца со стрелками. Дальше текущего месяца перейти нельзя.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({required this.month, required this.onShift, super.key});

  final DateTime month;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    return Row(
      children: [
        IconButton(
          tooltip: l10n.previousMonth,
          onPressed: () => onShift(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            DateFormat('LLLL y', l10n.localeName).format(month),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: l10n.nextMonth,
          onPressed: isCurrent ? null : () => onShift(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
