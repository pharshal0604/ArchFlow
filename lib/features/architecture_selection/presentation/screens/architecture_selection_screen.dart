// lib/features/architecture_selection/presentation/screens/architecture_selection_screen.dart

import 'package:archflow/core/router/routes.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/theme/app_text_styles.dart';
import 'package:archflow/shared/widgets/under_development_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ArchitectureSelectionScreen extends StatelessWidget {
  const ArchitectureSelectionScreen({super.key});

  void _navigateToUnderDevelopment(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UnderDevelopmentScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.archBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.95,
                      children: [
                        _ArchitectureCard(
                          icon: Icons.storage_outlined,
                          title: 'Backend\nArchitecture',
                          description:
                              'Generate a complete backend system architecture including API design, database schema, and microservices structure.',
                          gradientColors: const [
                            Color(0xFF667EEA),
                            Color(0xFF764BA2),
                          ],
                          onTap: () =>
                              context.push(AppRoutes.architectureBackend),
                        ),
                        _ArchitectureCard(
                          icon: Icons.web_outlined,
                          title: 'Frontend\nArchitecture',
                          description:
                              'Create a comprehensive frontend architecture with component hierarchy, state management patterns, and UI/UX guidelines.',
                          gradientColors: const [
                            Color(0xFFF093FB),
                            Color(0xFFF5576C),
                          ],
                          onTap: () =>
                              context.push(AppRoutes.architectureFrontend),
                        ),
                        _ArchitectureCard(
                          icon: Icons.data_object_outlined,
                          title: 'Database\nDesign',
                          description:
                              'Design optimized database schemas with entity relationships, indexes, and query optimization strategies.',
                          gradientColors: const [
                            Color(0xFF4FACFE),
                            Color(0xFF00F2FE),
                          ],
                          onTap: () =>
                              context.push(AppRoutes.architectureDatabase),
                        ),
                        _ArchitectureCard(
                          icon: Icons.api_outlined,
                          title: 'API\nDesign',
                          description:
                              'Generate RESTful or GraphQL API specifications with endpoints, request/response structures, and documentation.',
                          gradientColors: const [
                            Color(0xFF43E97B),
                            Color(0xFF38F9D7),
                          ],
                          onTap: () => _navigateToUnderDevelopment(context),
                        ),
                        _ArchitectureCard(
                          icon: Icons.download_outlined,
                          title: 'Export\nRequirements',
                          description:
                              'Export all collected requirements, user stories, and technical specifications in various formats.',
                          gradientColors: const [
                            Color(0xFFFA709A),
                            Color(0xFFFEE140),
                          ],
                          onTap: () => _navigateToUnderDevelopment(context),
                        ),
                        _ArchitectureCard(
                          icon: Icons.groups_outlined,
                          title: 'Team\nManagement',
                          description:
                              'Organize your development team by assigning roles, responsibilities, and tasks.',
                          gradientColors: const [
                            Color(0xFF30CFD0),
                            Color(0xFF330867),
                          ],
                          onTap: () => context.push(AppRoutes.team),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── matches ArchAppBar / FrontendAppBar / DbAppBar pattern exactly ─────────
  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.archBackground,
        border: Border(bottom: BorderSide(color: AppColors.archBorder)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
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
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Architecture ',
                  style: AppTextStyles.screenTitle,
                ),
                TextSpan(
                  text: 'Studio',
                  style: AppTextStyles.screenTitle.copyWith(
                    color: AppColors.nodeEdge,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.brandGreen.withOpacity(0.1),
            AppColors.brandGreen.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brandGreen.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.brandGreen.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.architecture_outlined,
              color: AppColors.brandGreen,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Architecture Tools',
                  style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap any card to start designing',
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchitectureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _ArchitectureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.gradientColors,
    required this.onTap,
  });

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.archSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.archBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: gradientColors.first.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 24),
              Text(
                title.replaceAll('\n', ' '),
                style: AppTextStyles.screenTitle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                description,
                style: AppTextStyles.bodyMedium.copyWith(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gradientColors.first,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Got it',
                    style: AppTextStyles.sectionHeader.copyWith(fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: gradientColors.first.withOpacity(0.1),
        highlightColor: gradientColors.first.withOpacity(0.05),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.archSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: gradientColors.first.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: gradientColors.first.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: AppTextStyles.sectionHeader, // ✅
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _showInfoDialog(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: gradientColors.first.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.info_outline,
                      size: 18,
                      color: gradientColors.first,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
