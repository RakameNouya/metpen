import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';

enum GiraffeState { idle, listening, success, empathetic, sleeping }

class GiraffeCharacter extends StatefulWidget {
  final GiraffeState state;
  final double size;

  const GiraffeCharacter({
    super.key,
    this.state = GiraffeState.idle,
    this.size = 240,
  });

  @override
  State<GiraffeCharacter> createState() => _GiraffeCharacterState();
}

class _GiraffeCharacterState extends State<GiraffeCharacter>
    with TickerProviderStateMixin {
  late final AnimationController _bobController;
  late final AnimationController _hopController;

  @override
  void initState() {
    super.initState();
    _bobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _hopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void didUpdateWidget(covariant GiraffeCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == GiraffeState.success &&
        oldWidget.state != GiraffeState.success) {
      _hopController.forward().then((_) => _hopController.reverse());
    }
  }

  @override
  void dispose() {
    _bobController.dispose();
    _hopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_bobController, _hopController]),
      builder: (context, _) {
        final bob = (_bobController.value - 0.5) * 6;
        final hop = -_hopController.value * 24;
        return Transform.translate(
          offset: Offset(0, bob + hop),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _GiraffePainter(state: widget.state),
            ),
          ),
        );
      },
    );
  }
}

class _GiraffePainter extends CustomPainter {
  final GiraffeState state;
  _GiraffePainter({required this.state});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()..color = AppColors.secondary;
    final spotPaint = Paint()..color = AppColors.primary.withOpacity(0.55);
    final outlinePaint = Paint()
      ..color = AppColors.text
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.55, w * 0.44, h * 0.32),
      Radius.circular(w * 0.12),
    );
    canvas.drawRRect(body, bodyPaint);
    canvas.drawRRect(body, outlinePaint);

    canvas.drawLine(Offset(w * 0.36, h * 0.85), Offset(w * 0.36, h * 0.95),
        outlinePaint..strokeWidth = 6);
    canvas.drawLine(Offset(w * 0.50, h * 0.85), Offset(w * 0.50, h * 0.95),
        outlinePaint);
    canvas.drawLine(Offset(w * 0.64, h * 0.85), Offset(w * 0.64, h * 0.95),
        outlinePaint);

    outlinePaint.strokeWidth = 2.5;

    final neck = Rect.fromLTWH(w * 0.46, h * 0.28, w * 0.10, h * 0.32);
    canvas.drawRect(neck, bodyPaint);
    canvas.drawRect(neck, outlinePaint);

    canvas.drawCircle(Offset(w * 0.40, h * 0.65), w * 0.04, spotPaint);
    canvas.drawCircle(Offset(w * 0.58, h * 0.70), w * 0.05, spotPaint);
    canvas.drawCircle(Offset(w * 0.49, h * 0.45), w * 0.03, spotPaint);

    final head = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.36, h * 0.16, w * 0.32, h * 0.20),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(head, bodyPaint);
    canvas.drawRRect(head, outlinePaint);

    canvas.drawLine(
      Offset(w * 0.42, h * 0.16),
      Offset(w * 0.40, h * 0.10),
      outlinePaint..strokeWidth = 4,
    );
    canvas.drawCircle(Offset(w * 0.395, h * 0.095), w * 0.025, bodyPaint);
    canvas.drawLine(
      Offset(w * 0.62, h * 0.16),
      Offset(w * 0.64, h * 0.10),
      outlinePaint,
    );
    canvas.drawCircle(Offset(w * 0.645, h * 0.095), w * 0.025, bodyPaint);
    outlinePaint.strokeWidth = 2.5;

    _drawFace(canvas, w, h, outlinePaint);
  }

  void _drawFace(Canvas canvas, double w, double h, Paint outline) {
    final eyePaint = Paint()..color = AppColors.text;
    final highlightPaint = Paint()..color = Colors.white;

    final leftEye = Offset(w * 0.44, h * 0.24);
    final rightEye = Offset(w * 0.60, h * 0.24);

    switch (state) {
      case GiraffeState.sleeping:
        canvas.drawLine(
          Offset(w * 0.42, h * 0.24),
          Offset(w * 0.46, h * 0.24),
          outline..strokeWidth = 3,
        );
        canvas.drawLine(
          Offset(w * 0.58, h * 0.24),
          Offset(w * 0.62, h * 0.24),
          outline,
        );
        outline.strokeWidth = 2.5;
        _drawZ(canvas, w * 0.68, h * 0.14, w * 0.05);
        _drawZ(canvas, w * 0.74, h * 0.08, w * 0.04);
        break;

      case GiraffeState.listening:
        canvas.drawCircle(leftEye, w * 0.035, eyePaint);
        canvas.drawCircle(rightEye, w * 0.035, eyePaint);
        canvas.drawCircle(leftEye.translate(w * 0.01, -w * 0.01),
            w * 0.012, highlightPaint);
        canvas.drawCircle(rightEye.translate(w * 0.01, -w * 0.01),
            w * 0.012, highlightPaint);
        canvas.drawCircle(leftEye.translate(-w * 0.015, w * 0.012),
            w * 0.007, highlightPaint);
        canvas.drawCircle(rightEye.translate(-w * 0.015, w * 0.012),
            w * 0.007, highlightPaint);
        break;

      case GiraffeState.empathetic:
        canvas.drawArc(
          Rect.fromCenter(center: leftEye, width: w * 0.06, height: w * 0.05),
          3.4,
          2.4,
          false,
          outline,
        );
        canvas.drawArc(
          Rect.fromCenter(center: rightEye, width: w * 0.06, height: w * 0.05),
          3.4,
          2.4,
          false,
          outline,
        );
        break;

      case GiraffeState.success:
        canvas.drawArc(
          Rect.fromCenter(center: leftEye, width: w * 0.07, height: w * 0.06),
          0.2,
          2.7,
          false,
          outline..strokeWidth = 3,
        );
        canvas.drawArc(
          Rect.fromCenter(center: rightEye, width: w * 0.07, height: w * 0.06),
          0.2,
          2.7,
          false,
          outline,
        );
        outline.strokeWidth = 2.5;
        break;

      case GiraffeState.idle:
        canvas.drawCircle(leftEye, w * 0.028, eyePaint);
        canvas.drawCircle(rightEye, w * 0.028, eyePaint);
        canvas.drawCircle(leftEye.translate(w * 0.008, -w * 0.008),
            w * 0.010, highlightPaint);
        canvas.drawCircle(rightEye.translate(w * 0.008, -w * 0.008),
            w * 0.010, highlightPaint);
        break;
    }

    if (state == GiraffeState.success) {
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(w * 0.52, h * 0.31),
            width: w * 0.12,
            height: w * 0.08),
        0.2,
        2.7,
        false,
        outline..strokeWidth = 3,
      );
    } else if (state == GiraffeState.empathetic) {
      canvas.drawLine(
        Offset(w * 0.48, h * 0.31),
        Offset(w * 0.56, h * 0.31),
        outline..strokeWidth = 3,
      );
    } else if (state == GiraffeState.sleeping) {
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(w * 0.52, h * 0.32),
            width: w * 0.06,
            height: w * 0.04),
        3.4,
        2.4,
        false,
        outline..strokeWidth = 2.5,
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(w * 0.52, h * 0.31),
            width: w * 0.10,
            height: w * 0.06),
        0.4,
        2.4,
        false,
        outline..strokeWidth = 2.5,
      );
    }
    outline.strokeWidth = 2.5;
  }

  void _drawZ(Canvas canvas, double x, double y, double size) {
    final paint = Paint()
      ..color = AppColors.textMuted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(x, y)
      ..lineTo(x + size, y)
      ..lineTo(x, y + size)
      ..lineTo(x + size, y + size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GiraffePainter old) => old.state != state;
}
