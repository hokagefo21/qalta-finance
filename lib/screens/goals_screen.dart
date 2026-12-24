import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/data_status.dart';
import '../cubit/goals_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/goal.dart';
import '../utils/app_error.dart';
import '../utils/money_format.dart';
import '../widgets/progress_bar.dart';
import '../widgets/state_view.dart';
import 'goal_dialogs.dart';

/// Финансовые цели и их наполнение.
class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabGoals),
        actions: [
          IconButton(
            tooltip: l10n.newGoal,
            onPressed: () => showGoalDialog(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: BlocBuilder<GoalsCubit, GoalsState>(
        builder: (context, state) => switch (state.status) {
          DataStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          DataStatus.failure => StateView(
            icon: Icons.cloud_off,
            text: state.error!.text(l10n),
            actionLabel: l10n.retry,
            onAction: context.read<GoalsCubit>().load,
          ),
          DataStatus.success when state.goals.isEmpty => StateView(
            icon: Icons.flag_outlined,
            text: l10n.noGoals,
            actionLabel: l10n.newGoal,
            onAction: () => showGoalDialog(context),
          ),
          DataStatus.success => ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: state.goals.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final goal = state.goals[index];
              return _GoalCard(goal, key: ValueKey(goal.id));
            },
          ),
        },
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard(this.goal, {super.key});

  final Goal goal;

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<GoalsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(goal.title),
        content: Text(l10n.deleteGoalQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final error = await cubit.delete(goal);
    if (error == null) return;
    messenger.showSnackBar(SnackBar(content: Text(error.text(l10n))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = l10n.localeName;
    final deadline = goal.deadline;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(goal.title, style: text.titleMedium)),
                IconButton(
                  tooltip: l10n.editGoal,
                  onPressed: () => showGoalDialog(context, goal: goal),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: l10n.delete,
                  onPressed: () => _delete(context),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Text(
              l10n.goalProgress(
                formatMoney(goal.saved, locale),
                formatMoney(goal.target, locale),
              ),
            ),
            if (deadline != null)
              Text(
                l10n.goalUntil(DateFormat.yMMMMd(locale).format(deadline)),
                style: text.bodySmall,
              ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ProgressBar(value: goal.progress),
            ),
            const SizedBox(height: 12),
            if (goal.isReached)
              Text(l10n.goalDone, style: text.titleSmall)
            else
              OutlinedButton(
                onPressed: () => showTopUpDialog(context, goal),
                child: Text(l10n.topUp),
              ),
          ],
        ),
      ),
    );
  }
}
