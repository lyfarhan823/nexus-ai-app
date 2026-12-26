import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Distinct rounded ribbon 'N' logo for Nexus AI (cyan -> indigo -> violet).
class NexusLogo extends StatelessWidget {
  const NexusLogo({
    super.key,
    this.size = 44,
    this.withContainer = true,
    this.withGlow = false,
  });

  final double size;
  final bool withContainer;
  final bool withGlow;

  @override
  Widget build(BuildContext context) {
    final mark = CustomPaint(
      size: Size.square(withContainer ? size * 0.62 : size),
      painter: const _NexusRibbonPainter(),
    );

    if (!withContainer) return mark;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: withGlow
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: size * 0.45,
                  offset: Offset(0, size * 0.14),
                ),
                BoxShadow(
                  color: AppColors.accentCyan.withValues(alpha: 0.18),
                  blurRadius: size * 0.32,
                  offset: Offset(-size * 0.08, size * 0.05),
                ),
              ]
            : AppShadows.card,
      ),
      alignment: Alignment.center,
      child: mark,
    );
  }
}

class _NexusRibbonPainter extends CustomPainter {
  const _NexusRibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = w * 0.22;

    final leftBarPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF38BDF8), Color(0xFF6366F1)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final diagPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFF38BDF8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final rightBarPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF8B5CF6), Color(0xFF2DD4BF)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final pad = stroke * 0.72;
    final leftX = pad;
    final rightX = w - pad;
    final topY = pad;
    final bottomY = h - pad;

    // Slight italic dynamic tilt matching the Nexus AI design sheet
    canvas.drawLine(
      Offset(leftX + w * 0.04, topY),
      Offset(leftX - w * 0.02, bottomY),
      leftBarPaint,
    );
    canvas.drawLine(
      Offset(rightX + w * 0.02, topY),
      Offset(rightX - w * 0.04, bottomY),
      rightBarPaint,
    );
    canvas.drawLine(
      Offset(leftX + w * 0.05, topY + h * 0.02),
      Offset(rightX - w * 0.05, bottomY - h * 0.02),
      diagPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
