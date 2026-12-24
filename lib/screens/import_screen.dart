import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/import_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/account.dart';
import '../models/bank_statement.dart';
import '../repositories/accounts_repository.dart';
import '../repositories/operations_repository.dart';
import '../repositories/statement_repository.dart';
import '../utils/app_error.dart';
import '../utils/kaspi_statement_parser.dart';
import '../utils/money_format.dart';
import '../widgets/labels.dart';
import '../widgets/state_view.dart';

/// Загрузка выписки Kaspi Gold.
class ImportScreen extends StatelessWidget {
  const ImportScreen({required this.accounts, super.key});

  final List<Account> accounts;

  static Route<void> route({
    required String uid,
    required List<Account> accounts,
  }) => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (context) => ImportCubit(
        context.read<StatementRepository>(),
        context.read<OperationsRepository>(),
        context.read<AccountsRepository>(),
        uid,
        accounts,
      ),
      child: ImportScreen(accounts: accounts),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.importTitle)),
      body: BlocBuilder<ImportCubit, ImportState>(
        builder: (context, state) => switch (state.stage) {
          ImportStage.start => _Start(state: state, accounts: accounts),
          ImportStage.reading || ImportStage.saving => const Center(
            child: CircularProgressIndicator(),
          ),
          ImportStage.review => _Review(state: state, accounts: accounts),
          ImportStage.done => StateView(
            icon: Icons.check_circle_outline,
            text: l10n.importDone(state.savedCount),
            actionLabel: l10n.importClose,
            onAction: () => Navigator.pop(context),
          ),
        },
      ),
    );
  }
}

/// Выбор счёта и файла.
class _Start extends StatelessWidget {
  const _Start({required this.state, required this.accounts});

  final ImportState state;
  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ImportCubit>();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(l10n.importHint),
        const SizedBox(height: 24),
        DropdownButtonFormField<String>(
          initialValue: state.accountId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.importAccount),
          items: [
            for (final account in accounts)
              DropdownMenuItem(
                value: account.id,
                child: Text(account.title(l10n)),
              ),
          ],
          onChanged: (id) => cubit.setAccount(id!),
        ),
        if (state.error != null) ...[
          const SizedBox(height: 16),
          Text(
            state.error!.text(l10n),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: cubit.pick,
          icon: const Icon(Icons.upload_file),
          label: Text(l10n.importPick),
        ),
      ],
    );
  }
}

/// Список найденных операций с галочками.
class _Review extends StatelessWidget {
  const _Review({required this.state, required this.accounts});

  final ImportState state;
  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ImportCubit>();
    final statement = state.statement!;
    final closing = statement.closing;
    final hasOwnTransfers = statement.rows.any(
      (row) => row.kind == StatementRowKind.ownTransfer,
    );
    final others = accounts.where((a) => a.id != state.accountId).toList();
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverList.list(
                children: [
                  if (closing != null && cubit.canUpdateBalance(statement))
                    CheckboxListTile(
                      value: state.updateBalance,
                      onChanged: (value) => cubit.setUpdateBalance(value!),
                      title: Text(
                        l10n.importBalance(
                          formatMoney(closing.balance, l10n.localeName),
                        ),
                      ),
                    ),
                  if (hasOwnTransfers && others.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      child: DropdownButtonFormField<String>(
                        initialValue: state.ownAccountId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.importOwnAccount,
                        ),
                        items: [
                          for (final account in others)
                            DropdownMenuItem(
                              value: account.id,
                              child: Text(account.title(l10n)),
                            ),
                        ],
                        onChanged: (id) => cubit.setOwnAccount(id!),
                      ),
                    ),
                ],
              ),
              SliverList.builder(
                itemCount: statement.rows.length,
                itemBuilder: (_, index) => _Row(state: state, index: index),
              ),
            ],
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (state.error != null)
                Text(
                  state.error!.text(l10n),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              FilledButton(
                onPressed: state.selected.isEmpty && !state.updateBalance
                    ? null
                    : cubit.save,
                child: Text(l10n.importSave(state.selected.length)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.state, required this.index});

  final ImportState state;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final row = state.rows[index];
    final money = formatMoney(row.amount, l10n.localeName);
    final date = DateFormat.MMMMd(l10n.localeName).format(row.date);
    final kind = switch (row.kind) {
      StatementRowKind.expense => guessCategory(row.details).label(l10n),
      StatementRowKind.income => l10n.typeIncome,
      StatementRowKind.ownTransfer => l10n.importOwnTransfer,
      StatementRowKind.cashOut => l10n.importCashOut,
    };
    final isDuplicate = state.duplicates.contains(index);
    return CheckboxListTile(
      controlAffinity: ListTileControlAffinity.leading,
      value: state.selected.contains(index),
      onChanged: state.canSelect(index)
          ? (_) => context.read<ImportCubit>().toggle(index)
          : null,
      title: Text(
        row.details.isEmpty ? kind : row.details,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '$date · $kind${isDuplicate ? '\n${l10n.importDuplicate}' : ''}',
      ),
      secondary: Text(
        '${row.kind == StatementRowKind.income ? '+' : '−'}$money',
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
