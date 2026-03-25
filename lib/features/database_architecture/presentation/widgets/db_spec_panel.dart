// lib/features/database_architecture/presentation/widgets/db_spec_panel.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/features/database_architecture/models/database_node.dart';

class DbSpecPanel extends StatelessWidget {
  final DatabaseNode node;
  final Animation<double> sizeAnim;
  final VoidCallback onClose;

  const DbSpecPanel({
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
              // Header row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: node.iconBg,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: node.iconColor.withOpacity(0.3),
                      ),
                    ),
                    child: Icon(node.icon, color: node.iconColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${node.name} Blueprint',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.panelTextPrimary,
                      ),
                    ),
                  ),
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
              const SizedBox(height: 14),
              // Overview quote
              Text(
                '"${node.overview}"',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 12,
                  color: AppColors.panelTextSub,
                  fontStyle: FontStyle.italic,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 18),
              // Two-column content
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Left: Database Internals ─────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionLabel(label: 'DATABASE INTERNALS'),
                        const SizedBox(height: 10),
                        ...node.internals.map(
                          (item) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 7),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.panelEndpointBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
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
                                      color: AppColors.panelTextSub,
                                      height: 1.4,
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
                  const SizedBox(width: 16),
                  // ── Right: Endpoints + Optimization tip ──────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ACCESS ENDPOINTS card (dark)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.dbEndpointsBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.archBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ACCESS ENDPOINTS',
                                style: GoogleFonts.spaceMono(
                                  fontSize: 8,
                                  color: AppColors.archTextMuted,
                                  letterSpacing: 1.3,
                                  fontWeight: FontWeight.w700,
                                ),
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
                                    color: const Color(0xFF0D1420),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: AppColors.archBorder,
                                    ),
                                  ),
                                  child: Text(
                                    ep,
                                    style: GoogleFonts.spaceMono(
                                      fontSize: 10,
                                      color: AppColors.archTextSub,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        // OPTIMIZATION TIP card (amber)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.dbOptimizationBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.dbOptimizationFg.withOpacity(
                                0.3,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.flash_on,
                                    color: AppColors.dbOptimizationFg,
                                    size: 11,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'OPTIMIZATION TIP',
                                    style: GoogleFonts.spaceMono(
                                      fontSize: 8,
                                      color: AppColors.dbOptimizationFg,
                                      letterSpacing: 0.9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Text(
                                node.optimizationTip,
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 11,
                                  color: AppColors.panelTextSub,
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

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.spaceMono(
        fontSize: 8,
        color: AppColors.panelLabel,
        letterSpacing: 1.3,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
