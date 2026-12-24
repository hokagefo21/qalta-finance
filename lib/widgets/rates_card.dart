import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../cubit/data_status.dart';
import '../cubit/rates_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/exchange_rates.dart';
import '../utils/app_error.dart';
import 'state_view.dart';

/// Справочные курсы валют. Операции в тенге от них не зависят.
class RatesCard extends StatelessWidget {
  const RatesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: BlocBuilder<RatesCubit, RatesState>(
        builder: (context, state) => switch (state.status) {
          DataStatus.loading => const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          ),
          DataStatus.failure => StateView(
            icon: Icons.cloud_off,
            text: state.error!.text(l10n),
            actionLabel: l10n.retry,
            onAction: context.read<RatesCubit>().load,
          ),
          DataStatus.success when state.rates!.tenge.isEmpty => StateView(
            icon: Icons.currency_exchange,
            text: l10n.ratesEmpty,
            actionLabel: l10n.retry,
            onAction: context.read<RatesCubit>().load,
          ),
          DataStatus.success => _Rates(state.rates!),
        },
      ),
    );
  }
}

class _Rates extends StatelessWidget {
  const _Rates(this.rates);

  final ExchangeRates rates;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final number = NumberFormat('#,##0.00', l10n.localeName);
    final date = DateFormat.MMMMd(l10n.localeName).format(rates.updatedAt);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.rates, style: text.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final MapEntry(key: code, value: tenge)
                  in rates.tenge.entries)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(code, style: text.bodySmall),
                      Text(number.format(tenge), style: text.titleMedium),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(l10n.ratesDate(date), style: text.bodySmall),
          // Ссылка на источник обязательна по условиям бесплатного доступа.
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => launchUrl(
              Uri.parse('https://www.exchangerate-api.com'),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text('Rates By Exchange Rate API'),
          ),
        ],
      ),
    );
  }
}
