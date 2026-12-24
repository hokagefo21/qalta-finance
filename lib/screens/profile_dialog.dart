import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/profile_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import '../widgets/form_dialog.dart';
import '../widgets/money_field.dart';

/// Правка имени и лимита трат на месяц.
Future<void> showProfileDialog(BuildContext context) {
  final cubit = context.read<ProfileCubit>();
  return showDialog(
    context: context,
    builder: (_) => _ProfileDialog(cubit: cubit),
  );
}

class _ProfileDialog extends StatefulWidget {
  const _ProfileDialog({required this.cubit});

  final ProfileCubit cubit;

  @override
  State<_ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<_ProfileDialog> {
  late final _name = TextEditingController(
    text: widget.cubit.state.profile.name,
  );
  late final _limit = TextEditingController(
    text: '${widget.cubit.state.profile.monthlyLimit}',
  );

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormDialog(
      title: l10n.editProfile,
      onSave: () => widget.cubit.save(
        UserProfile(
          name: _name.text.trim(),
          monthlyLimit: int.parse(_limit.text),
        ),
      ),
      fields: [
        TextFormField(
          controller: _name,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l10n.name),
        ),
        MoneyField(
          controller: _limit,
          label: l10n.monthlyLimit,
          helper: l10n.limitHint,
          errorText: l10n.invalidBalance,
          allowZero: true,
        ),
      ],
    );
  }
}
