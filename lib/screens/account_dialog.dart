import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/accounts_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/account.dart';
import '../utils/app_error.dart';
import '../utils/validators.dart';
import '../widgets/labels.dart';

/// Открывает окно счёта: нового или уже существующего.
Future<void> showAccountDialog(BuildContext context, {Account? account}) {
  final cubit = context.read<AccountsCubit>();
  return showDialog(
    context: context,
    builder: (_) => _AccountDialog(cubit: cubit, account: account),
  );
}

class _AccountDialog extends StatefulWidget {
  const _AccountDialog({required this.cubit, this.account});

  final AccountsCubit cubit;
  final Account? account;

  @override
  State<_AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends State<_AccountDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.account?.name);
  late final _balance = TextEditingController(
    text: '${widget.account?.balance ?? 0}',
  );
  late AccountKind _kind = widget.account?.kind ?? AccountKind.card;
  bool _saving = false;
  AppErrorType? _error;

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final before = widget.account;
    final balance = int.parse(_balance.text);
    final error = await widget.cubit.save(
      Account(
        id: before?.id ?? '',
        name: _name.text.trim(),
        kind: _kind,
        balance: balance,
        // Новая отметка времени нужна, только если остаток указали заново.
        balanceAt: before?.balance == balance
            ? before!.balanceAt
            : DateTime.now(),
      ),
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.account == null ? l10n.newAccount : l10n.editAccount),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              DropdownButtonFormField<AccountKind>(
                initialValue: _kind,
                decoration: InputDecoration(labelText: l10n.accountKind),
                items: [
                  for (final kind in AccountKind.values)
                    DropdownMenuItem(
                      value: kind,
                      child: Text(kind.label(l10n)),
                    ),
                ],
                onChanged: (kind) => setState(() => _kind = kind!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                maxLength: 30,
                decoration: InputDecoration(
                  labelText: l10n.accountName,
                  hintText: _kind.label(l10n),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _balance,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[-0-9]')),
                  LengthLimitingTextInputFormatter(12),
                ],
                decoration: InputDecoration(labelText: l10n.accountBalance),
                validator: (value) => Validators.balance(value ?? '')
                    ? null
                    : l10n.invalidBalance,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!.text(l10n),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _saving ? null : _save, child: Text(l10n.save)),
      ],
    );
  }
}
