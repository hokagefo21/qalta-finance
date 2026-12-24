import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/goals_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/goal.dart';
import '../widgets/form_dialog.dart';
import '../widgets/money_field.dart';

/// Создание или правка цели.
Future<void> showGoalDialog(BuildContext context, {Goal? goal}) {
  final cubit = context.read<GoalsCubit>();
  return showDialog(
    context: context,
    builder: (_) => _GoalDialog(cubit: cubit, goal: goal),
  );
}

/// Пополнение цели.
Future<void> showTopUpDialog(BuildContext context, Goal goal) {
  final cubit = context.read<GoalsCubit>();
  return showDialog(
    context: context,
    builder: (_) => _TopUpDialog(cubit: cubit, goal: goal),
  );
}

class _GoalDialog extends StatefulWidget {
  const _GoalDialog({required this.cubit, this.goal});

  final GoalsCubit cubit;
  final Goal? goal;

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  late final _title = TextEditingController(text: widget.goal?.title);
  late final _target = TextEditingController(
    text: widget.goal?.target.toString(),
  );
  late final _saved = TextEditingController(text: '${widget.goal?.saved ?? 0}');
  late DateTime? _deadline = widget.goal?.deadline;

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _saved.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final current = _deadline;
    // У старой цели срок мог пройти, поэтому нижняя граница сдвигается.
    final first = current != null && current.isBefore(now) ? current : now;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: first,
      lastDate: DateTime(now.year + 30),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final deadline = _deadline;
    return FormDialog(
      title: widget.goal == null ? l10n.newGoal : l10n.editGoal,
      onSave: () => widget.cubit.save(
        Goal(
          id: widget.goal?.id ?? '',
          title: _title.text.trim(),
          target: int.parse(_target.text),
          saved: int.parse(_saved.text),
          deadline: _deadline,
        ),
      ),
      fields: [
        TextFormField(
          controller: _title,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.goalTitle),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? l10n.requiredField : null,
        ),
        MoneyField(
          controller: _target,
          label: l10n.goalTarget,
          errorText: l10n.invalidAmount,
        ),
        MoneyField(
          controller: _saved,
          label: l10n.goalSaved,
          errorText: l10n.invalidBalance,
          allowZero: true,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.deadline),
          subtitle: Text(
            deadline == null
                ? l10n.noDeadline
                : DateFormat.yMMMMd(l10n.localeName).format(deadline),
          ),
          trailing: deadline == null
              ? const Icon(Icons.event)
              : IconButton(
                  tooltip: l10n.clearDeadline,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _deadline = null),
                ),
          onTap: _pickDeadline,
        ),
      ],
    );
  }
}

class _TopUpDialog extends StatefulWidget {
  const _TopUpDialog({required this.cubit, required this.goal});

  final GoalsCubit cubit;
  final Goal goal;

  @override
  State<_TopUpDialog> createState() => _TopUpDialogState();
}

class _TopUpDialogState extends State<_TopUpDialog> {
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormDialog(
      title: widget.goal.title,
      onSave: () => widget.cubit.topUp(widget.goal, int.parse(_amount.text)),
      fields: [
        MoneyField(
          controller: _amount,
          autofocus: true,
          label: l10n.amount,
          helper: l10n.topUpHint,
          errorText: l10n.invalidAmount,
        ),
      ],
    );
  }
}
