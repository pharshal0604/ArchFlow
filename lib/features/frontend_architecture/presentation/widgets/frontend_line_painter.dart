// lib/features/frontend_architecture/presentation/widgets/frontend_line_painter.dart

import 'package:flutter/material.dart';
import 'package:archflow/features/frontend_architecture/models/frontend_node.dart';

/// No GlobalKey, no findRenderObject — positions come directly from node data.
class FrontendLinePainter extends CustomPainter {
  final List<FrontendNode> nodes;
  final List<(String, String)> activeConnections;
  final String? selectedId;
  final double flowProgress;
  final double revealProgress;

  const FrontendLinePainter({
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
    final dx = (to.dx - from.dx).abs() * 0.52;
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

    const dashLen = 14.0;
    const gap = 30.0;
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
    for (final (fromId, toId) in kFrontendAllConnections) {
      final from = _center(fromId);
      final to = _center(toId);
      if (from == null || to == null) continue;

      final color = frontendConnectionColor(fromId, toId);
      final path = _curvePath(from, to);
      final active = _isActive(fromId, toId);

      // Base faint line — always visible, dims when something else is selected
      final baseOpacity = selectedId == null
          ? 0.07
          : active
          ? 0.14
          : 0.03;

      canvas.drawPath(
        path,
        Paint()
          ..color = color.withOpacity(baseOpacity)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke,
      );

      // Animated dashes — only for active connections
      if (active && revealProgress > 0) {
        _drawFlowDashes(canvas, path, color, revealProgress);
      }
    }
  }

  @override
  bool shouldRepaint(covariant FrontendLinePainter old) =>
      old.flowProgress != flowProgress ||
      old.revealProgress != revealProgress ||
      old.selectedId != selectedId ||
      old.activeConnections.length != activeConnections.length;
}
