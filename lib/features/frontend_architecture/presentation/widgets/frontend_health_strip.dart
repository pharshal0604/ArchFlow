// lib/features/frontend_architecture/presentation/widgets/frontend_health_strip.dart

import 'package:archflow/core/constants/app_enums.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/theme/app_text_styles.dart';
import 'package:archflow/features/frontend_architecture/models/frontend_node.dart';
import 'package:flutter/material.dart';

// ✅ google_fonts removed — no longer needed

class FrontendHealthStrip extends StatelessWidget {
  const FrontendHealthStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final online = kFrontendNodes
        .where((n) => n.status == NodeStatus.online)
        .length;
    final degraded = kFrontendNodes
        .where((n) => n.status == NodeStatus.degraded)
        .length;
    final offline = kFrontendNodes
        .where((n) => n.status == NodeStatus.offline)
        .length;
    final total = kFrontendNodes.length;
    final score = ((online / total) * 100).round();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.archSurface,
        border: Border(bottom: BorderSide(color: AppColors.archBorder)),
      ),
      child: Row(
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$score%',
                  style: AppTextStyles.healthScore.copyWith(
                    // ✅
                    color: score >= 80
                        ? AppColors.nodeGreen
                        : score >= 50
                        ? AppColors.nodeAmber
                        : AppColors.nodeRed,
                  ),
                ),
                TextSpan(
                  text: ' health',
                  style: AppTextStyles.monoLabel, // ✅
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: online / total,
                backgroundColor: AppColors.archBorder,
                valueColor: AlwaysStoppedAnimation(
                  score >= 80 ? AppColors.nodeGreen : AppColors.nodeAmber,
                ),
                minHeight: 4,
              ),
            ),
          ),
          const SizedBox(width: 16),
          _StatChip(count: online, label: 'UP', color: AppColors.nodeGreen),
          const SizedBox(width: 8),
          if (degraded > 0) ...[
            _StatChip(
              count: degraded,
              label: 'DEG',
              color: AppColors.nodeAmber,
            ),
            const SizedBox(width: 8),
          ],
          if (offline > 0)
            _StatChip(count: offline, label: 'DOWN', color: AppColors.nodeRed),
          const SizedBox(width: 8),
          Text('$total NODES', style: AppTextStyles.monoLabel), // ✅
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  const _StatChip({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$count $label',
        style: AppTextStyles.monoSmall.copyWith(
          // ✅
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
