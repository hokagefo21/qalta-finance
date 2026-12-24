import 'package:material_ui/material_ui.dart';

import '../utils/theme.dart';

/// Шкала, которая плавно наполняется до нового значения.
class ProgressBar extends StatelessWidget {
  const ProgressBar({required this.value, this.color, super.key});

  /// Доля от 0 до 1.
  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, shown, _) => LinearProgressIndicator(
        value: shown,
        minHeight: 10,
        borderRadius: BorderRadius.circular(5),
        color: color ?? theme.colorScheme.primary,
        backgroundColor: theme.extension<AppColors>()!.tint,
      ),
    );
  }
}
