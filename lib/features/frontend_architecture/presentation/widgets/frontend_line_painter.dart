// lib/features/frontend_architecture/presentation/widgets/frontend_line_painter.dart

import 'package:archflow/features/frontend_architecture/models/frontend_node.dart';
import 'package:flutter/material.dart';

class FrontendLinePainter extends CustomPainter {
  final List<(String, String)> activeConnections;
  final Offset? Function(String id)
  centerFn; // ← non-const, drop const constructor
  final double flowProgress;
  final double revealProgress;

  FrontendLinePainter({
    // ← NOT const
    required this.activeConnections,
    required this.centerFn,
    required this.flowProgress,
    required this.revealProgress,
  });

  Path _curvePath(Offset from, Offset to) {
    final dx = (to.dx - from.dx) * 0.55;
    return Path()
      ..moveTo(from.dx, from.dy)
      ..cubicTo(from.dx + dx, from.dy, to.dx - dx, to.dy, to.dx, to.dy);
  }

  void _drawFlowDashes(Canvas canvas, Path path, Color color, double opacity) {
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final total = metric.length;
    final dashPaint = Paint()
      ..color = color.withOpacity(0.9 * opacity)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const dashLen = 16.0;
    const gap = 32.0;
    final period = dashLen + gap;
    final offset = flowProgress * total * 1.5 % period;
    double pos = -period + offset;
    while (pos < total) {
      final start = pos.clamp(0.0, total);
      final end = (pos + dashLen).clamp(0.0, total);
      if (end > start) {
        canvas.drawPath(metric.extractPath(start, end), dashPaint);
      }
      pos += period;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (activeConnections.isEmpty || revealProgress == 0) return;
    for (final (fromId, toId) in activeConnections) {
      final from = centerFn(fromId);
      final to = centerFn(toId);
      if (from == null || to == null) continue;
      final color = frontendConnectionColor(fromId, toId);
      final path = _curvePath(from, to);
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withOpacity(0.13 * revealProgress)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
      _drawFlowDashes(canvas, path, color, revealProgress);
    }
  }

  @override
  bool shouldRepaint(covariant FrontendLinePainter old) =>
      old.flowProgress != flowProgress ||
      old.revealProgress != revealProgress ||
      old.activeConnections.length != activeConnections.length;
}
