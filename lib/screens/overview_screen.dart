import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/accounts_cubit.dart';
import '../cubit/data_status.dart';
import '../cubit/operations_cubit.dart';
import '../cubit/profile_cubit.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_error.dart';
import '../utils/money_format.dart';
import '../utils/theme.dart';
import '../widgets/labels.dart';
import '../widgets/month_switcher.dart';
import '../widgets/progress_bar.dart';
import '../widgets/rates_card.dart';
import '../widgets/state_view.dart';
import 'account_dialog.dart';

/// Общий остаток, итоги месяца и список счетов.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabOverview)),
      body: BlocBuilder<AccountsCubit, AccountsState>(
        builder: (context, state) => switch (state.status) {
          DataStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          DataStatus.failure => StateView(
            icon: Icons.cloud_off,
            text: state.error!.text(l10n),
            actionLabel: l10n.retry,
            onAction: context.read<AccountsCubit>().load,
          ),
          DataStatus.success when state.accounts.isEmpty => StateView(
            icon: Icons.account_balance_wallet_outlined,
            text: l10n.noAccounts,
            actionLabel: l10n.newAccount,
            onAction: () => showAccountDialog(context),
          ),
          DataStatus.success => _Content(state),
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content(this.state);

  final AccountsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _TotalCard(total: state.total),
        const SizedBox(height: 24),
        const _MonthSummary(),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: Text(l10n.accounts, style: text.titleMedium)),
            TextButton.icon(
              onPressed: () => showAccountDialog(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.newAccount),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (final account in state.accounts)
                ListTile(
                  leading: Icon(account.kind.icon),
                  title: Text(account.title(l10n)),
                  trailing: Text(
                    formatMoney(account.balance, l10n.localeName),
                    style: text.titleMedium,
                  ),
                  onTap: () => showAccountDialog(context, account: account),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const RatesCard(),
      ],
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      decoration: BoxDecoration(
        color: Theme.of(context).extension<AppColors>()!.hero,
        // Форма кармана: сверху углы меньше, снизу больше.
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(12),
          bottom: Radius.circular(36),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.totalBalance, style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              formatMoney(total, l10n.localeName),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 38,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OperationsCubit, OperationsState>(
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          final cubit = context.read<OperationsCubit>();
          return Column(
            children: [
              MonthSwitcher(month: state.month, onShift: cubit.shiftMonth),
              const SizedBox(height: 8),
              switch (state.status) {
                DataStatus.loading => const LinearProgressIndicator(),
                DataStatus.failure => StateView(
                  icon: Icons.cloud_off,
                  text: state.error!.text(l10n),
                  actionLabel: l10n.retry,
                  onAction: cubit.retry,
                ),
                DataStatus.success => Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _Figure(l10n.spent, state.spent)),
                        const SizedBox(width: 12),
                        Expanded(child: _Figure(l10n.earned, state.earned)),
                      ],
                    ),
                    _LimitBar(spent: state.spent),
                  ],
                ),
              },
            ],
          );
        },
      );
}

/// Сколько осталось до лимита месяца. Без лимита ничего не показывает.
class _LimitBar extends StatelessWidget {
  const _LimitBar({required this.spent});

  final int spent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final limit = context.watch<ProfileCubit>().state.profile.monthlyLimit;
    if (limit == 0) return const SizedBox.shrink();
    final left = limit - spent;
    final isOver = left < 0;
    final amount = formatMoney(left.abs(), l10n.localeName);
    final error = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            isOver ? l10n.limitOver(amount) : l10n.limitLeft(amount),
            style: isOver ? TextStyle(color: error) : null,
          ),
          ProgressBar(
            value: isOver ? 1 : spent / limit,
            color: isOver ? error : null,
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.amount);

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final locale = AppLocalizations.of(context).localeName;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.bodyMedium),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(formatMoney(amount, locale), style: text.titleLarge),
            ),
          ],
        ),
      ),
    );
  }
}
