import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../utils/app_error.dart';

/// Окно с полями и кнопкой «Сохранить». Само проверяет поля, блокирует кнопку
/// на время сохранения, показывает ошибку и закрывается при успехе.
class FormDialog extends StatefulWidget {
  const FormDialog({
    required this.title,
    required this.fields,
    required this.onSave,
    super.key,
  });

  final String title;
  final List<Widget> fields;

  /// Возвращает ошибку или null, если всё сохранилось.
  final Future<AppErrorType?> Function() onSave;

  @override
  State<FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<FormDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  AppErrorType? _error;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final error = await widget.onSave();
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
      title: Text(widget.title),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                ...widget.fields,
                if (_error != null)
                  Text(
                    _error!.text(l10n),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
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
