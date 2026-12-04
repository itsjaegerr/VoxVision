import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/learning.dart';

class SceneCanvas extends StatelessWidget {
  const SceneCanvas({required this.scene, super.key});

  final LearningScene scene;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: const Color(0xFF0C1727),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return InteractiveViewer(
              minScale: .65,
              maxScale: 2.5,
              boundaryMargin: const EdgeInsets.all(80),
              child: CustomPaint(
                size: Size(
                  math.max(constraints.maxWidth, 460.0).toDouble(),
                  math.max(constraints.maxHeight, 330.0).toDouble(),
                ),
                painter: _ScenePainter(scene),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.scene);

  final LearningScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFF0C1727);
    canvas.drawRect(Offset.zero & size, background);
    _drawGrid(canvas, size);

    final positions = <String, Offset>{};
    for (final node in scene.nodes) {
      positions[node.id] = Offset(size.width * node.x, size.height * node.y);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF55708D)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (final pair in scene.connectors) {
      if (pair.length != 2) continue;
      final from = positions[pair[0]];
      final to = positions[pair[1]];
      if (from == null || to == null) continue;
      canvas.drawLine(from, to, linePaint);
      _drawArrow(canvas, from, to);
    }

    for (final node in scene.nodes) {
      final center = positions[node.id];
      if (center == null) continue;
      _drawNode(canvas, size, center, node);
    }
    _drawText(canvas, scene.title, const Offset(24, 22), 17, const Color(0xFFEDF7FF), true);
    _drawText(canvas, scene.summary, Offset(24, size.height - 34), 12, const Color(0xFFAABBD0), false);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF16263A)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawArrow(Canvas canvas, Offset from, Offset to) {
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const length = 10.0;
    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(to.dx - length * math.cos(angle - .45), to.dy - length * math.sin(angle - .45))
      ..moveTo(to.dx, to.dy)
      ..lineTo(to.dx - length * math.cos(angle + .45), to.dy - length * math.sin(angle + .45));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF63D8E8)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawNode(Canvas canvas, Size size, Offset center, SceneNode node) {
    final width = math.min(180.0, size.width * .31).toDouble();
    final rect = Rect.fromCenter(center: center, width: width, height: 76);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(15));
    canvas.drawRRect(
      rrect,
      Paint()..color = node.highlighted ? const Color(0xFF34315A) : const Color(0xFF15253A),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = node.highlighted ? const Color(0xFFB7A6FF) : const Color(0xFF63D8E8)
        ..strokeWidth = node.highlighted ? 2 : 1
        ..style = PaintingStyle.stroke,
    );
    _drawCenteredText(canvas, node.label, center.translate(0, -9), 12, Colors.white, true, width - 16);
    _drawCenteredText(
      canvas,
      node.detail,
      center.translate(0, 13),
      10,
      const Color(0xFFB5C5D8),
      false,
      width - 16,
    );
  }

  void _drawCenteredText(
    Canvas canvas,
    String value,
    Offset center,
    double fontSize,
    Color color,
    bool bold,
    double maxWidth,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
  }

  void _drawText(Canvas canvas, String text, Offset offset, double size, Color color, bool bold) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 420);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) => oldDelegate.scene != scene;
}
