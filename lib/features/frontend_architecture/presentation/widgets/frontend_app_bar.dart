// lib/features/frontend_architecture/presentation/widgets/frontend_app_bar.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:archflow/core/theme/app_color.dart';

class FrontendAppBar extends StatelessWidget {
  final Animation<double> pulseAnim;

  const FrontendAppBar({super.key, required this.pulseAnim});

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
                      'LIVE ORCHESTRATION',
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
                        text: 'Frontend ',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      TextSpan(
                        text: 'Infrastructure',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 20,
                          color: AppColors.nodeEdge,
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
            // WEB VITALS metric
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'WEB VITALS',
                  style: GoogleFonts.spaceMono(
                    fontSize: 9,
                    color: AppColors.archTextMuted,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '98',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 22,
                          color: AppColors.nodeGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: '/100',
                        style: GoogleFonts.spaceMono(
                          fontSize: 10,
                          color: AppColors.archTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
