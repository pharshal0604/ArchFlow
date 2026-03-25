// lib/features/backend_architecture/presentation/widgets/arch_filter_chips.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/constants/app_enums.dart';
import 'package:archflow/core/constants/app_enum_extensions.dart';

class ArchFilterChips extends StatelessWidget {
  final NodeType? selected;
  final ValueChanged<NodeType?> onChanged;

  const ArchFilterChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final types = [null, ...NodeType.values];
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        color: AppColors.archBackground,
        border: Border(bottom: BorderSide(color: AppColors.archBorder)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: types.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final type = types[i];
          final isActive = selected == type;
          final label = type == null ? 'ALL' : type.label;
          return GestureDetector(
            onTap: () => onChanged(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.nodeEdge.withOpacity(0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? AppColors.nodeEdge : AppColors.archBorder,
                ),
              ),
              child: Text(
                label,
                style: GoogleFonts.spaceMono(
                  fontSize: 9,
                  color: isActive
                      ? AppColors.nodeEdge
                      : AppColors.archTextMuted,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
