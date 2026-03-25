// lib/features/backend_architecture/presentation/widgets/arch_dot_grid.dart

import 'package:flutter/material.dart';
import 'package:archflow/core/theme/app_color.dart';

class ArchDotGrid extends StatelessWidget {
  const ArchDotGrid({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DotGridPainter());
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.archBorder.withOpacity(0.5);
    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
