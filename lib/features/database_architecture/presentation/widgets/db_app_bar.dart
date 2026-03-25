// lib/features/database_architecture/presentation/widgets/db_app_bar.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:archflow/core/theme/app_color.dart';

class DbAppBar extends StatelessWidget {
  final Animation<double> pulseAnim;

  const DbAppBar({super.key, required this.pulseAnim});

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
            // Back button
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
            // Title section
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
                      'DATA INTEGRITY: ONLINE',
                      style: GoogleFonts.spaceMono(
                        fontSize: 10,
                        color: AppColors.nodeGreen,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Database Cluster ',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      TextSpan(
                        text: 'Mesh',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 20,
                          color: AppColors.nodeTeal,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Two-stat block: IOPS + STATUS separated by divider
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _StatBlock(
                  label: 'IOPS',
                  value: '12.5k',
                  valueColor: AppColors.nodeEdge,
                ),
                Container(
                  width: 1,
                  height: 32,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  color: AppColors.archBorder,
                ),
                _StatBlock(
                  label: 'STATUS',
                  value: 'HEALTHY',
                  valueColor: AppColors.nodeGreen,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatBlock({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: GoogleFonts.spaceMono(
            fontSize: 9,
            color: AppColors.archTextMuted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 20,
            color: valueColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
