import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/operation.dart';
import '../utils/money_format.dart';
import '../utils/theme.dart';
import 'labels.dart';

/// Строка операции в списке.
class OperationTile extends StatelessWidget {
  const OperationTile({
    required this.operation,
    required this.accountTitle,
    required this.onTap,
    super.key,
  });

  final Operation operation;
  final String accountTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final money = formatMoney(operation.amount, l10n.localeName);
    final note = operation.note;
    return ListTile(
      onTap: onTap,
      leading: Hero(
        tag: 'operation-${operation.id}',
        child: OperationIcon(operation.icon),
      ),
      title: Text(operation.title(l10n)),
      subtitle: Text(
        note.isEmpty ? accountTitle : '$accountTitle · $note',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        switch (operation.type) {
          OperationType.expense => '−$money',
          OperationType.income => '+$money',
          OperationType.transfer => money,
        },
        style: theme.textTheme.titleMedium?.copyWith(
          color: operation.type == OperationType.income
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Значок категории на цветной плитке.
class OperationIcon extends StatelessWidget {
  const OperationIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: theme.extension<AppColors>()!.tint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: theme.colorScheme.primary),
    );
  }
}
