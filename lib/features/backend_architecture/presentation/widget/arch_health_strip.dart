// lib/features/backend_architecture/presentation/widgets/arch_health_strip.dart

import 'package:archflow/features/backend_architecture/model/service_node.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/constants/app_enums.dart';

class ArchHealthStrip extends StatelessWidget {
  const ArchHealthStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final online = kArchNodes
        .where((n) => n.status == NodeStatus.online)
        .length;
    final degraded = kArchNodes
        .where((n) => n.status == NodeStatus.degraded)
        .length;
    final offline = kArchNodes
        .where((n) => n.status == NodeStatus.offline)
        .length;
    final total = kArchNodes.length;
    final score = ((online / total) * 100).round();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.archSurface,
        border: Border(bottom: BorderSide(color: AppColors.archBorder)),
      ),
      child: Row(
        children: [
          // Health score
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$score%',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: score >= 80
                        ? AppColors.nodeGreen
                        : score >= 50
                        ? AppColors.nodeAmber
                        : AppColors.nodeRed,
                  ),
                ),
                TextSpan(
                  text: ' health',
                  style: GoogleFonts.spaceMono(
                    fontSize: 9,
                    color: AppColors.archTextMuted,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Progress bar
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
          // Individual counts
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
          // Total nodes
          Text(
            '$total NODES',
            style: GoogleFonts.spaceMono(
              fontSize: 9,
              color: AppColors.archTextMuted,
              letterSpacing: 1,
            ),
          ),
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
        style: GoogleFonts.spaceMono(
          fontSize: 8,
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
