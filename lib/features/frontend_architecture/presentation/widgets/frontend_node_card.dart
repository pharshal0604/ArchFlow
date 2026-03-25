// lib/features/frontend_architecture/presentation/widgets/frontend_node_card.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/constants/app_enum_extensions.dart';
import 'package:archflow/features/frontend_architecture/models/frontend_node.dart';

class FrontendNodeCard extends StatelessWidget {
  final FrontendNode node;
  final bool isSelected;
  final bool isConnected;
  final bool dimmed;
  final VoidCallback onTap;

  const FrontendNodeCard({
    super.key,
    required this.node,
    required this.isSelected,
    required this.isConnected,
    required this.dimmed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: dimmed ? 0.22 : 1.0,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: isSelected ? FrontendNode.kW + 16 : FrontendNode.kW,
          height: isSelected ? FrontendNode.kH + 14 : FrontendNode.kH,
          decoration: BoxDecoration(
            color: AppColors.archSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? node.iconColor.withOpacity(0.9)
                  : isConnected
                  ? node.iconColor.withOpacity(0.45)
                  : AppColors.archBorder,
              width: isSelected ? 1.6 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: node.iconColor.withOpacity(0.30),
                      blurRadius: 20,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: node.iconBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: node.iconColor.withOpacity(0.22),
                      ),
                    ),
                    child: Icon(node.icon, color: node.iconColor, size: 14),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.archSurfaceDeep,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.archBorder),
                    ),
                    child: Text(
                      node.type.label,
                      style: GoogleFonts.spaceMono(
                        fontSize: 7,
                        color: AppColors.archTextMuted,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                node.name,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.nodeGreen,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.nodeGreen.withOpacity(0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'VERIFIED',
                    style: GoogleFonts.spaceMono(
                      fontSize: 8,
                      color: AppColors.nodeGreen,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isSelected
                        ? Icons.keyboard_arrow_down
                        : Icons.arrow_forward,
                    color: AppColors.archBorderMuted,
                    size: 12,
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
