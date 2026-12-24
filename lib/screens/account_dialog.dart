import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/accounts_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/account.dart';
import '../utils/app_error.dart';
import '../utils/validators.dart';
import '../widgets/form_dialog.dart';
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
  late final _name = TextEditingController(text: widget.account?.name);
  late final _balance = TextEditingController(
    text: '${widget.account?.balance ?? 0}',
  );
  late AccountKind _kind = widget.account?.kind ?? AccountKind.card;

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  Future<AppErrorType?> _save() {
    final before = widget.account;
    final balance = int.parse(_balance.text);
    return widget.cubit.save(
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
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormDialog(
      title: widget.account == null ? l10n.newAccount : l10n.editAccount,
      onSave: _save,
      fields: [
        DropdownButtonFormField<AccountKind>(
          initialValue: _kind,
          decoration: InputDecoration(labelText: l10n.accountKind),
          items: [
            for (final kind in AccountKind.values)
              DropdownMenuItem(value: kind, child: Text(kind.label(l10n))),
          ],
          onChanged: (kind) => setState(() => _kind = kind!),
        ),
        TextFormField(
          controller: _name,
          maxLength: 30,
          decoration: InputDecoration(
            labelText: l10n.accountName,
            hintText: _kind.label(l10n),
          ),
        ),
        TextFormField(
          controller: _balance,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[-0-9]')),
            LengthLimitingTextInputFormatter(12),
          ],
          decoration: InputDecoration(labelText: l10n.accountBalance),
          validator: (value) =>
              Validators.balance(value ?? '') ? null : l10n.invalidBalance,
        ),
      ],
    );
  }
}
