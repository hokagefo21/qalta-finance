import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/accounts_cubit.dart';
import '../cubit/operation_form_cubit.dart';
import '../cubit/operations_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/account.dart';
import '../models/operation.dart';
import '../repositories/operations_repository.dart';
import '../utils/app_error.dart';
import '../widgets/labels.dart';
import '../widgets/money_field.dart';
import '../widgets/operation_tile.dart';

/// Открывает форму операции. Если операцию удалили, предлагает её вернуть.
Future<void> openOperationForm(
  BuildContext context,
  String uid, [
  Operation? operation,
]) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final cubit = context.read<OperationsCubit>();
  final accounts = context.read<AccountsCubit>().state.accounts;
  if (accounts.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.noAccounts)));
    return;
  }
  final deleted = await Navigator.of(context).push(
    OperationFormScreen.route(uid: uid, accounts: accounts, initial: operation),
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

/// Создание и правка операции.
class OperationFormScreen extends StatefulWidget {
  const OperationFormScreen({required this.accounts, this.initial, super.key});

  final List<Account> accounts;
  final Operation? initial;

  /// Экран возвращает операцию, если её удалили, иначе null.
  static Route<Operation> route({
    required String uid,
    required List<Account> accounts,
    Operation? initial,
  }) => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (context) => OperationFormCubit(
        context.read<OperationsRepository>(),
        uid,
        accounts,
        initial: initial,
      ),
      child: OperationFormScreen(accounts: accounts, initial: initial),
    ),
  );

  @override
  State<OperationFormScreen> createState() => _OperationFormScreenState();
}

class _OperationFormScreenState extends State<OperationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.initial?.amount.toString(),
  );
  late final _note = TextEditingController(text: widget.initial?.note);
  late OperationType _type = widget.initial?.type ?? OperationType.expense;
  late OperationCategory? _category =
      widget.initial?.category ?? OperationCategory.of(_type).firstOrNull;
  late DateTime _date = widget.initial?.date ?? DateTime.now();

  // Счёт выбран, только если он есть в списке: иначе Dropdown упадёт.
  late String? _accountId = widget.initial == null
      ? widget.accounts.firstOrNull?.id
      : _existing(widget.initial!.accountId);
  late String? _toAccountId = _existing(widget.initial?.toAccountId);

  String? _existing(String? id) =>
      widget.accounts.any((account) => account.id == id) ? id : null;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _setType(OperationType type) => setState(() {
    _type = type;
    _category = OperationCategory.of(type).firstOrNull;
  });

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    // Время оставляем прежним: по нему сортируются операции одного дня.
    setState(
      () => _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _date.hour,
        _date.minute,
        _date.second,
      ),
    );
  }

  /// Операция из текущих значений формы.
  Operation _draft() => Operation(
    id: widget.initial?.id ?? '',
    type: _type,
    amount: int.tryParse(_amount.text) ?? 0,
    accountId: _accountId ?? '',
    toAccountId: _type == OperationType.transfer ? _toAccountId ?? '' : null,
    category: _category,
    date: _date,
    note: _note.text.trim(),
    source: widget.initial?.source ?? OperationSource.manual,
  );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<OperationFormCubit>().save(_draft());
  }

  void _onStateChanged(BuildContext context, OperationFormState state) {
    switch (state.status) {
      case FormStatus.saved:
        Navigator.pop(context);
      case FormStatus.deleted:
        Navigator.pop(context, widget.initial);
      case FormStatus.editing || FormStatus.saving:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initial = widget.initial;
    final isTransfer = _type == OperationType.transfer;
    return BlocConsumer<OperationFormCubit, OperationFormState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final isBusy = state.status != FormStatus.editing;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              initial == null ? l10n.newOperation : l10n.editOperation,
            ),
            actions: [
              if (initial != null)
                IconButton(
                  tooltip: l10n.delete,
                  onPressed: isBusy
                      ? null
                      : context.read<OperationFormCubit>().delete,
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SegmentedButton<OperationType>(
                  showSelectedIcon: false,
                  segments: [
                    for (final type in OperationType.values)
                      ButtonSegment(value: type, label: Text(type.label(l10n))),
                  ],
                  selected: {_type},
                  onSelectionChanged: (types) => _setType(types.first),
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Hero(
                        tag: 'operation-${initial?.id}',
                        child: OperationIcon(
                          _category?.icon ?? Icons.swap_horiz,
                        ),
                      ),
                    ),
                    Expanded(
                      child: MoneyField(
                        controller: _amount,
                        autofocus: initial == null,
                        label: l10n.amount,
                        errorText: l10n.invalidAmount,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (!isTransfer) ...[
                  // Ключ по типу пересоздаёт поле: у доходов другие категории.
                  DropdownButtonFormField<OperationCategory>(
                    key: ValueKey(_type),
                    initialValue: _category,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.category),
                    items: [
                      for (final category in OperationCategory.of(_type))
                        DropdownMenuItem(
                          value: category,
                          child: Text(category.label(l10n)),
                        ),
                    ],
                    onChanged: (value) => setState(() => _category = value),
                  ),
                  const SizedBox(height: 16),
                ],
                _accountField(
                  label: isTransfer ? l10n.fromAccount : l10n.account,
                  value: _accountId,
                  onChanged: (id) => setState(() => _accountId = id),
                ),
                const SizedBox(height: 16),
                if (isTransfer) ...[
                  _accountField(
                    label: l10n.toAccount,
                    value: _toAccountId,
                    onChanged: (id) => setState(() => _toAccountId = id),
                    differentFrom: () => _accountId,
                  ),
                  const SizedBox(height: 16),
                ],
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event),
                  title: Text(l10n.date),
                  subtitle:
                      _accountId != null &&
                          _draft().balanceChanges(widget.accounts).isEmpty
                      ? Text(l10n.balanceUnchanged)
                      : null,
                  trailing: Text(
                    DateFormat.yMMMMd(l10n.localeName).format(_date),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _note,
                  maxLength: 80,
                  decoration: InputDecoration(labelText: l10n.note),
                ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      state.error!.text(l10n),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: isBusy ? null : _save,
                  child: isBusy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.save),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _accountField({
    required String label,
    required String? value,
    required ValueChanged<String?> onChanged,
    String? Function()? differentFrom,
  }) {
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<String>(
      key: ValueKey(label),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final account in widget.accounts)
          DropdownMenuItem(value: account.id, child: Text(account.title(l10n))),
      ],
      onChanged: onChanged,
      validator: (id) {
        if (id == null) return l10n.chooseAccount;
        if (id == differentFrom?.call()) return l10n.sameAccount;
        return null;
      },
    );
  }
}
