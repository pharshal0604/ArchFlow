// lib/features/frontend_architecture/presentation/widgets/frontend_app_bar.dart

import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class FrontendAppBar extends StatelessWidget {
  final Animation<double> pulseAnim;
  final int onlineCount;
  final int degradedCount;

  const FrontendAppBar({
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
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context), // or context.pop()
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.archTextSub,
                size: 16,
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Frontend ',
                        style: AppTextStyles.screenTitle,
                      ),
                      TextSpan(
                        text: 'Architecture',
                        style: AppTextStyles.screenTitle.copyWith(
                          color: AppColors.nodeEdge,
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
          style: AppTextStyles.monoSmall.copyWith(color: color), // ✅
        ),
      ],
    );
  }
}
