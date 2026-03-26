// lib/features/database_architecture/presentation/widgets/db_app_bar.dart

import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

// ✅ google_fonts removed — no longer needed

class DbAppBar extends StatelessWidget {
  final Animation<double> pulseAnim;
  final int onlineCount;
  final int degradedCount;

  const DbAppBar({
    super.key,
    required this.pulseAnim,
    required this.onlineCount,
    required this.degradedCount,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseAnim,
      builder: (_, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          color: AppColors.archBackground,
          border: Border(bottom: BorderSide(color: AppColors.archBorder)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.archBorder),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.archTextSub,
                  size: 14,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color.lerp(
                          AppColors.nodeGreen,
                          const Color(0xFF27AE60),
                          pulseAnim.value,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.nodeGreen.withOpacity(
                              0.4 + 0.4 * pulseAnim.value,
                            ),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'DATA INTEGRITY ONLINE',
                      style: AppTextStyles.statusActive,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Database Cluster ',
                        style: AppTextStyles.screenTitle,
                      ),
                      TextSpan(
                        text: 'Mesh',
                        style: AppTextStyles.screenTitle.copyWith(
                          color: AppColors.nodeTeal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _StatBadge(
                  count: onlineCount,
                  label: 'ONLINE',
                  color: AppColors.nodeGreen,
                ),
                if (degradedCount > 0) ...[
                  const SizedBox(height: 4),
                  _StatBadge(
                    count: degradedCount,
                    label: 'DEGRADED',
                    color: AppColors.nodeAmber,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  const _StatBadge({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 5),
        Text(
          '$count $label',
          style: AppTextStyles.monoSmall.copyWith(color: color),
        ),
      ],
    );
  }
}
