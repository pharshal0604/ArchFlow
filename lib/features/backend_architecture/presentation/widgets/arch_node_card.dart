// lib/features/backend_architecture/presentation/widgets/arch_node_card.dart

import 'package:archflow/core/constants/app_enums.dart';
import 'package:archflow/features/backend_architecture/models/service_node.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/constants/app_enum_extensions.dart';

class ArchNodeCard extends StatelessWidget {
  final ServiceNode node;
  final bool isSelected;
  final bool isConnected;
  final bool dimmed;
  final VoidCallback onTap;

  const ArchNodeCard({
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
      opacity: dimmed ? 0.25 : 1.0,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 130,
          decoration: BoxDecoration(
            color: AppColors.archSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? node.iconColor.withOpacity(0.85)
                  : isConnected
                  ? node.iconColor.withOpacity(0.45)
                  : AppColors.archBorder,
              width: isSelected ? 1.8 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: node.iconColor.withOpacity(0.28),
                      blurRadius: 22,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Icon container
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: node.iconBg,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: node.iconColor.withOpacity(0.22),
                      ),
                    ),
                    child: Icon(node.icon, color: node.iconColor, size: 16),
                  ),
                  const Spacer(),
                  // Type badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.archSurfaceDeep,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.archBorder),
                    ),
                    child: Text(
                      node.type.label,
                      style: GoogleFonts.spaceMono(
                        fontSize: 7,
                        color: AppColors.archTextMuted,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                node.name,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  ArchStatusDot(status: node.status),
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
                  // ── Uptime badge (replaces connection count) ──────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: node.status == NodeStatus.degraded
                          ? AppColors.nodeAmber.withOpacity(0.1)
                          : AppColors.nodeGreen.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      node.uptime,
                      style: GoogleFonts.spaceMono(
                        fontSize: 7,
                        color: node.status == NodeStatus.degraded
                            ? AppColors.nodeAmber
                            : AppColors.nodeGreen,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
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

// ─── Status Dot ───────────────────────────────────────────────────────────────

class ArchStatusDot extends StatefulWidget {
  final NodeStatus status;
  const ArchStatusDot({super.key, required this.status});

  @override
  State<ArchStatusDot> createState() => _ArchStatusDotState();
}

class _ArchStatusDotState extends State<ArchStatusDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);

    if (widget.status == NodeStatus.degraded ||
        widget.status == NodeStatus.syncing) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.status.color;
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, _) => Container(
        // ← FIXED: __ not _
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3 + 0.5 * _anim.value),
              blurRadius: 4 + 6 * _anim.value,
            ),
          ],
        ),
      ),
    );
  }
}
