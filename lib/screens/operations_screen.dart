import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/accounts_cubit.dart';
import '../cubit/data_status.dart';
import '../cubit/operations_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/app_user.dart';
import '../models/operation.dart';
import '../utils/app_error.dart';
import '../widgets/labels.dart';
import '../widgets/month_switcher.dart';
import '../widgets/operation_tile.dart';
import '../widgets/state_view.dart';
import 'operation_form_screen.dart';

/// Список операций месяца по дням с фильтром по типу.
class OperationsScreen extends StatelessWidget {
  const OperationsScreen({required this.user, super.key});

  final AppUser user;

  /// Открывает форму. Если операцию удалили, предлагает её вернуть.
  Future<void> _openForm(BuildContext context, [Operation? operation]) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<OperationsCubit>();
    final accounts = context.read<AccountsCubit>().state.accounts;
    final deleted = await Navigator.of(context).push(
      OperationFormScreen.route(
        uid: user.uid,
        accounts: accounts,
        initial: operation,
      ),
    );
    if (deleted == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.operationDeleted),
        duration: const Duration(seconds: 6),
        persist: false,
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () async {
            final error = await cubit.restore(deleted, accounts);
            if (error == null) return;
            messenger.showSnackBar(SnackBar(content: Text(error.text(l10n))));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<OperationsCubit>();
    final hasAccounts = context.select<AccountsCubit, bool>(
      (cubit) => cubit.state.accounts.isNotEmpty,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabOperations)),
      floatingActionButton: hasAccounts
          ? FloatingActionButton(
              tooltip: l10n.addOperation,
              onPressed: () => _openForm(context),
              child: const Icon(Icons.add),
            )
          : null,
      body: BlocBuilder<OperationsCubit, OperationsState>(
        builder: (context, state) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: MonthSwitcher(
                month: state.month,
                onShift: cubit.shiftMonth,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                spacing: 8,
                children: [
                  for (final MapEntry(key: filter, value: label) in {
                    OperationsState.allFilter: l10n.filterAll,
                    for (final type in OperationType.values)
                      type.name: type.filterLabel(l10n),
                    for (final category in OperationCategory.of(
                      OperationType.expense,
                    ))
                      category.name: category.label(l10n),
                  }.entries)
                    ChoiceChip(
                      label: Text(label),
                      selected: state.filter == filter,
                      onSelected: (_) => cubit.setFilter(filter),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (state.status) {
                DataStatus.loading => const Center(
                  child: CircularProgressIndicator(),
                ),
                DataStatus.failure => StateView(
                  icon: Icons.cloud_off,
                  text: state.error!.text(l10n),
                  actionLabel: l10n.retry,
                  onAction: cubit.retry,
                ),
                DataStatus.success when state.visible.isEmpty => StateView(
                  icon: Icons.receipt_long_outlined,
                  text: !hasAccounts
                      ? l10n.noAccounts
                      : state.operations.isEmpty
                      ? l10n.noOperations
                      : l10n.noFiltered,
                  actionLabel: hasAccounts ? l10n.addOperation : null,
                  onAction: () => _openForm(context),
                ),
                DataStatus.success => _OperationList(
                  operations: state.visible,
                  onOpen: (operation) => _openForm(context, operation),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OperationList extends StatelessWidget {
  const _OperationList({required this.operations, required this.onOpen});

  final List<Operation> operations;
  final ValueChanged<Operation> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accounts = context.watch<AccountsCubit>().state;
    final dayFormat = DateFormat.MMMMd(l10n.localeName);

    // Список уже отсортирован по дате, поэтому дни идут подряд.
    final days = <DateTime, List<Operation>>{};
    for (final operation in operations) {
      final date = operation.date;
      final day = DateTime(date.year, date.month, date.day);
      days.putIfAbsent(day, () => []).add(operation);
    }

    String accountTitle(Operation operation) {
      final from = accounts.byId(operation.accountId)?.title(l10n) ?? '';
      final to = accounts.byId(operation.toAccountId)?.title(l10n);
      return to == null ? from : '$from → $to';
    }

    return ListView(
      // Снизу оставлено место, чтобы кнопка «+» не закрывала последнюю строку.
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      children: [
        for (final MapEntry(key: day, value: items) in days.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Text(
              dayFormat.format(day),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          Card(
            child: Column(
              children: [
                for (final operation in items)
                  OperationTile(
                    key: ValueKey(operation.id),
                    operation: operation,
                    accountTitle: accountTitle(operation),
                    onTap: () => onOpen(operation),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
