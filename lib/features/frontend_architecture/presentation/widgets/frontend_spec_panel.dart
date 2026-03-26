// lib/features/frontend_architecture/presentation/widgets/frontend_spec_panel.dart

import 'package:archflow/core/constants/app_enum_extensions.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/theme/app_text_styles.dart';
import 'package:archflow/features/frontend_architecture/models/frontend_node.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';

class FrontendSpecPanel extends StatelessWidget {
  final FrontendNode node;
  final TabController tabController;
  final VoidCallback onClose;
  final List<FrontendNode> allNodes;
  final ScrollController scrollController;

  const FrontendSpecPanel({
    super.key,
    required this.node,
    required this.tabController,
    required this.onClose,
    required this.allNodes,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.archSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(
          top: BorderSide(color: node.iconColor.withOpacity(0.35), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: node.iconColor.withOpacity(0.12),
            blurRadius: 30,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.archBorder),
          TabBar(
            controller: tabController,
            labelColor: node.iconColor,
            unselectedLabelColor: AppColors.archTextMuted,
            indicatorColor: node.iconColor,
            indicatorSize: TabBarIndicatorSize.label,
            dividerColor: Colors.transparent,
            labelStyle: AppTextStyles.monoLabelBold, // ✅ replaced
            unselectedLabelStyle: AppTextStyles.monoLabel, // ✅ replaced
            tabs: const [
              Tab(text: 'OVERVIEW'),
              Tab(text: 'IMPL'),
              Tab(text: 'ENDPOINTS'),
              Tab(text: 'PERF'),
            ],
          ),
          Flexible(
            child: TabBarView(
              controller: tabController,
              children: [
                FrontendOverviewTab(
                  node: node,
                  allNodes: allNodes,
                  scrollController: scrollController,
                ),
                FrontendImplTab(node: node),
                FrontendEndpointsTab(node: node),
                FrontendPerfTab(node: node),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 0),
      child: Column(
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.archBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: node.iconBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: node.iconColor.withOpacity(0.3)),
                ),
                child: Icon(node.icon, color: node.iconColor, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(node.name, style: AppTextStyles.sectionHeader), // ✅
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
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
                          style: AppTextStyles.monoSmall.copyWith(
                            // ✅
                            color: node.status.color,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: node.iconBg,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: node.iconColor.withOpacity(0.25),
                            ),
                          ),
                          child: Text(
                            node.type.label,
                            style: AppTextStyles.monoTiny.copyWith(
                              // ✅
                              color: node.iconColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.archBorder,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: AppColors.archTextMuted,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FrontendOverviewTab extends StatelessWidget {
  final FrontendNode node;
  final List<FrontendNode> allNodes;
  final ScrollController scrollController;

  const FrontendOverviewTab({
    super.key,
    required this.node,
    required this.allNodes,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkdownBody(
            data: node.overview,
            styleSheet: MarkdownStyleSheet(
              p: AppTextStyles.bodyMedium,
              strong: AppTextStyles.bodyBold,
              code: GoogleFonts.spaceMono(
                fontSize: 11,
                color: AppColors.nodeTeal,
                backgroundColor: AppColors.archSurfaceDeep,
              ),
            ),
          ),
          if (node.connectedTo.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('CONNECTS TO', style: AppTextStyles.monoLabel), // ✅
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: node.connectedTo.map((id) {
                final target = allNodes.firstWhere((n) => n.id == id);
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: target.iconBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: target.iconColor.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(target.icon, color: target.iconColor, size: 11),
                      const SizedBox(width: 5),
                      Text(
                        target.name,
                        style: AppTextStyles.nodeName.copyWith(
                          // ✅
                          fontSize: 10,
                          color: target.iconColor,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class FrontendImplTab extends StatelessWidget {
  final FrontendNode node;
  const FrontendImplTab({super.key, required this.node});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: node.implementation
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: node.iconBg,
                        border: Border.all(color: node.iconColor, width: 1.5),
                      ),
                      child: Icon(Icons.check, size: 9, color: node.iconColor),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(item, style: AppTextStyles.bodyBold), // ✅
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class FrontendEndpointsTab extends StatelessWidget {
  final FrontendNode node;
  const FrontendEndpointsTab({super.key, required this.node});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: node.endpoints
            .map(
              (ep) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.archBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.archBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.link, color: node.iconColor, size: 12),
                    const SizedBox(width: 8),
                    Text(ep, style: AppTextStyles.endpoint), // ✅
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class FrontendPerfTab extends StatelessWidget {
  final FrontendNode node;
  const FrontendPerfTab({super.key, required this.node});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.archBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: node.iconColor.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flash_on, color: node.iconColor, size: 14),
                const SizedBox(width: 6),
                Text(
                  'PERFORMANCE TIP',
                  style: AppTextStyles.monoLabelBold.copyWith(
                    // ✅
                    color: node.iconColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            MarkdownBody(
              data: node.performanceTip,
              styleSheet: MarkdownStyleSheet(
                p: AppTextStyles.bodyMedium,
                strong: AppTextStyles.bodyBold,
                code: GoogleFonts.spaceMono(
                  fontSize: 11,
                  color: AppColors.nodeAmber,
                  backgroundColor: AppColors.archSurfaceDeep,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
