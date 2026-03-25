// lib/features/database_architecture/presentation/widgets/db_line_painter.dart

import 'package:flutter/material.dart';
import 'package:archflow/features/database_architecture/models/database_node.dart';

class DbLinePainter extends CustomPainter {
  final List<DatabaseNode> nodes;
  final List<(String, String)> activeConnections;
  final String? selectedId;
  final double flowProgress;
  final double revealProgress;

  const DbLinePainter({
    required this.nodes,
    required this.activeConnections,
    required this.selectedId,
    required this.flowProgress,
    required this.revealProgress,
  });

  Offset? _center(String id) {
    try {
      return nodes.firstWhere((n) => n.id == id).center;
    } catch (_) {
      return null;
    }
  }

  bool _isActive(String a, String b) =>
      activeConnections.contains((a, b)) || activeConnections.contains((b, a));

  Path _curvePath(Offset from, Offset to) {
    final dx = (to.dx - from.dx).abs() * 0.5;
    return Path()
      ..moveTo(from.dx, from.dy)
      ..cubicTo(from.dx + dx, from.dy, to.dx - dx, to.dy, to.dx, to.dy);
  }

  void _drawFlowDashes(Canvas canvas, Path path, Color color, double opacity) {
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final total = metric.length;

    final paint = Paint()
      ..color = color.withOpacity(0.9 * opacity)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const dashLen = 12.0;
    const gap = 28.0;
    final period = dashLen + gap;
    final offset = (flowProgress * total * 1.5) % period;

    double pos = -period + offset;
    while (pos < total) {
      final start = pos.clamp(0.0, total);
      final end = (pos + dashLen * opacity).clamp(0.0, total);
      if (end > start) {
        canvas.drawPath(metric.extractPath(start, end), paint);
      }
      pos += period;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final (fromId, toId) in kDbAllConnections) {
      final from = _center(fromId);
      final to = _center(toId);
      if (from == null || to == null) continue;

      final color = dbConnectionColor(fromId, toId);
      final path = _curvePath(from, to);
      final active = _isActive(fromId, toId);

      final baseOpacity = selectedId == null
          ? 0.08
          : active
          ? 0.15
          : 0.03;

      canvas.drawPath(
        path,
        Paint()
          ..color = color.withOpacity(baseOpacity)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke,
      );

      if (active && revealProgress > 0) {
        _drawFlowDashes(canvas, path, color, revealProgress);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DbLinePainter old) =>
      old.flowProgress != flowProgress ||
      old.revealProgress != revealProgress ||
      old.selectedId != selectedId ||
      old.activeConnections.length != activeConnections.length;
}
