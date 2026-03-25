// lib/features/database_architecture/presentation/widgets/db_node_card.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/constants/app_enum_extensions.dart';
import 'package:archflow/features/database_architecture/models/database_node.dart';

class DbNodeCard extends StatelessWidget {
  final DatabaseNode node;
  final bool isSelected;
  final bool isConnected;
  final bool dimmed;
  final VoidCallback onTap;

  const DbNodeCard({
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
          width: isSelected ? DatabaseNode.kW + 14 : DatabaseNode.kW,
          height: isSelected ? DatabaseNode.kH + 12 : DatabaseNode.kH,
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
                      color: node.iconColor.withOpacity(0.28),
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
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: node.iconBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: node.iconColor.withOpacity(0.25),
                      ),
                    ),
                    child: Icon(node.icon, color: node.iconColor, size: 15),
                  ),
                  const Spacer(),
                  // Type badge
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
              const SizedBox(height: 9),
              Text(
                node.name.toUpperCase(),
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  // Syncing pulse dot
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: node.status.color,
                      boxShadow: [
                        BoxShadow(
                          color: node.status.color.withOpacity(0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    node.status.name.toUpperCase(),
                    style: GoogleFonts.spaceMono(
                      fontSize: 8,
                      color: node.status.color,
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
