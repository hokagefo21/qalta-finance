import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/app_config.dart';
import '../utils/theme.dart';

/// Анимация логотипа при запуске: две половины съезжаются навстречу друг другу,
/// со щелчком соединяются и пружинят, затем проявляется название.
/// В конце вызывает [onFinished].
class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.onFinished, super.key});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );

  /// Момент щелчка: доля от всей длительности.
  static const _clickAt = 0.5;

  // Один контроллер на всё, у каждой части свой отрезок времени.
  late final _appear = _part(0, 0.12, Curves.easeOut);
  late final _slide = _part(0.12, 0.42, Curves.easeInOutCubic);
  late final _join = _part(0.42, _clickAt, Curves.easeIn);
  late final _bounce = _part(_clickAt, 0.78, Curves.elasticOut);
  late final _name = _part(0.58, 0.82, Curves.easeOut);
  bool _clicked = false;

  Animation<double> _part(double begin, double end, Curve curve) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(begin, end, curve: curve),
      );

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_vibrateOnClick)
      ..addStatusListener((status) {
        if (status.isCompleted) widget.onFinished();
      })
      ..forward();
  }

  /// Короткая вибрация в момент, когда половины соединились.
  void _vibrateOnClick() {
    if (_clicked || _controller.value < _clickAt) return;
    _clicked = true;
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.brand,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _appear,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, child) => Transform.scale(
                // До щелчка размер чуть меньше, после пружинит к обычному.
                scale: 0.88 + 0.12 * _bounce.value,
                child: child,
              ),
              child: CustomPaint(
                size: const Size(140, 145),
                painter: _LogoPainter(slide: _slide, join: _join),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FadeTransition(
            opacity: _name,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.4),
                end: Offset.zero,
              ).animate(_name),
              child: Text(
                appName,
                style: Theme.of(context).textTheme.displaySmall
                    ?.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Рисует логотип по координатам из assets/icon/app_icon.png.
class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.slide, required this.join})
    : super(repaint: Listenable.merge([slide, join]));

  /// От 0 (половины разъехались по высоте) до 1 (стоят вровень).
  final Animation<double> slide;

  /// От 0 (между половинами щель) до 1 (соединились).
  final Animation<double> join;

  static const _width = 560.0;
  static const _height = 580.0;

  static final _pocket = Path()
    ..moveTo(0, 40)
    ..arcToPoint(const Offset(40, 0), radius: const Radius.circular(40))
    ..lineTo(520, 0)
    ..arcToPoint(const Offset(560, 40), radius: const Radius.circular(40))
    ..lineTo(560, 300)
    ..arcTo(const Rect.fromLTWH(0, 20, 560, 560), 0, math.pi, false)
    ..close();

  static final _tenge = Path()
    ..addRect(const Rect.fromLTWH(120, 104, 320, 64))
    ..addRect(const Rect.fromLTWH(120, 212, 320, 64))
    ..addRect(const Rect.fromLTWH(248, 276, 64, 170));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _width);
    if (join.value == 1) {
      // Целиком, без обрезки, чтобы посередине не осталось тонкого шва.
      _drawLogo(canvas);
      return;
    }
    final height = 300 * (1 - slide.value);
    final gap = 28 * (1 - join.value);
    _drawHalf(canvas, left: 0, offset: Offset(-gap, height));
    _drawHalf(canvas, left: _width / 2, offset: Offset(gap, -height));
  }

  void _drawHalf(
    Canvas canvas, {
    required double left,
    required Offset offset,
  }) {
    canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..clipRect(Rect.fromLTWH(left, 0, _width / 2, _height));
    _drawLogo(canvas);
    canvas.restore();
  }

  void _drawLogo(Canvas canvas) => canvas
    ..drawPath(_pocket, Paint()..color = AppTheme.sun)
    ..drawPath(_tenge, Paint()..color = AppTheme.onSun);

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) =>
      oldDelegate.slide != slide || oldDelegate.join != join;
}
