// lib/features/frontend_architecture/presentation/widgets/frontend_spec_panel.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/features/frontend_architecture/models/frontend_node.dart';

class FrontendSpecPanel extends StatelessWidget {
  final FrontendNode node;
  final Animation<double> sizeAnim;
  final VoidCallback onClose;

  const FrontendSpecPanel({
    super.key,
    required this.node,
    required this.sizeAnim,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: sizeAnim,
      axisAlignment: 1,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 340),
        decoration: BoxDecoration(
          color: AppColors.panelBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 30,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.panelBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Panel header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1420),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(node.icon, color: node.iconColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MODULE SPECIFICATION',
                          style: GoogleFonts.spaceMono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: AppColors.panelTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Ref: ${node.id.toUpperCase()}',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 12,
                            color: AppColors.panelLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.verifiedBadgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'SYSTEM VERIFIED',
                          style: GoogleFonts.spaceMono(
                            fontSize: 8,
                            color: AppColors.verifiedBadgeFg,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onClose,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.panelEndpointBg,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Icon(
                            Icons.close,
                            color: AppColors.panelLabel,
                            size: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: AppColors.panelBorder),
              const SizedBox(height: 16),
              // Two-column content
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Left column ─────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeader(
                          icon: Icons.language,
                          label: 'EXECUTIVE OVERVIEW',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '"${node.overview}"',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 11,
                            color: AppColors.panelTextSub,
                            fontStyle: FontStyle.italic,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SectionHeader(
                          icon: Icons.code,
                          label: 'IMPLEMENTATION BLUEPRINT',
                        ),
                        const SizedBox(height: 8),
                        ...node.implementation.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 15,
                                  height: 15,
                                  margin: const EdgeInsets.only(top: 1),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.nodeGreen,
                                      width: 1.4,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 8,
                                    color: AppColors.nodeGreen,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: GoogleFonts.spaceGrotesk(
                                      fontSize: 11,
                                      color: const Color(0xFF2D3748),
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  // ── Right column ────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeader(
                          icon: Icons.data_object,
                          label: 'INTERNAL ENDPOINTS',
                        ),
                        const SizedBox(height: 8),
                        ...node.endpoints.map(
                          (ep) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.panelEndpointBg,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: AppColors.panelBorder),
                            ),
                            child: Text(
                              ep,
                              style: GoogleFonts.spaceMono(
                                fontSize: 10,
                                color: AppColors.panelTextSub,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Performance insight card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.performanceCard,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.flash_on,
                                    color: Colors.white70,
                                    size: 11,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'PERFORMANCE INSIGHT',
                                    style: GoogleFonts.spaceMono(
                                      fontSize: 8,
                                      color: Colors.white70,
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                node.performanceTip,
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 10,
                                  color: Colors.white.withOpacity(0.88),
                                  height: 1.5,
                                ),
                              ),
                            ],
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
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 11, color: AppColors.nodeGreen),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.spaceMono(
            fontSize: 8,
            color: AppColors.panelLabel,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
