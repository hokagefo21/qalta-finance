import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Поле для суммы в целых тенге: только цифры, не больше десяти.
class MoneyField extends StatelessWidget {
  const MoneyField({
    required this.controller,
    required this.label,
    required this.errorText,
    this.helper,
    this.allowZero = false,
    this.autofocus = false,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String errorText;
  final String? helper;
  final bool allowZero;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(10),
    ],
    decoration: InputDecoration(labelText: label, helperText: helper),
    validator: (value) {
      final amount = int.tryParse(value ?? '');
      final isValid = amount != null && (allowZero || amount > 0);
      return isValid ? null : errorText;
    },
  );
}
