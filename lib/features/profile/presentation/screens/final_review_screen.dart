import 'package:archflow/core/constants/app_enums.dart';
import 'package:archflow/core/constants/app_enum_extensions.dart';
import 'package:archflow/core/router/routes.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/features/auth/data/models/profile_request_model.dart';
import 'package:archflow/features/auth/presentation/providers/onboarding_notifier.dart';
import 'package:archflow/features/auth/presentation/providers/profile_provider.dart';
import 'package:archflow/shared/widgets/step_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class FinalReviewScreen extends ConsumerStatefulWidget {
  const FinalReviewScreen({super.key});

  @override
  ConsumerState<FinalReviewScreen> createState() => _FinalReviewScreenState();
}

class _FinalReviewScreenState extends ConsumerState<FinalReviewScreen> {
  bool _confirmed = false;

  Widget _pill(String text, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: GoogleFonts.lato(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
    VoidCallback? onEdit,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.brandGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppColors.brandGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                if (onEdit != null)
                  InkWell(
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: AppColors.brandGreen,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Edit',
                            style: GoogleFonts.lato(
                              color: AppColors.brandGreen,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 6, right: 10),
            decoration: const BoxDecoration(
              color: AppColors.brandGreen,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.lato(
                  fontSize: 14,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitProfile() async {
    final s = ref.read(onboardingProvider);

    final profile = ProfileRequestModel(
      education: s.educationLevel?.backendValue ?? 'UNDERGRADUATE',
      background: s.csBackground?.backendValue ?? 'CS_IT',
      coreSubjects: s.coreSubjects,
      skills: s.skills
          .map(
            (skill) => SkillModel(
              skill: skill.skill?.backendValue ?? 'OTHER',
              level: skill.level?.backendValue ?? 'BEGINNER',
            ),
          )
          .toList(),
      primaryGoal: s.primaryGoal?.backendValue ?? 'LEARNING_FUNDAMENTALS',
      timeline: s.timeline?.backendValue ?? 'THREE_MONTHS',
      frontendTechnology: s.techStack.isNotEmpty ? s.techStack[0] : null,
      backendTechnology: s.techStack.length > 1 ? s.techStack[1] : null,
      apiKnowledge: s.techStack.length > 2 ? s.techStack[2] : null,
      architectureExperience: s.architectureLevel?.backendValue,
      familiarConcepts: s.familiarConcepts,
      databaseKnowledge: DatabaseKnowledgeModel(
        databaseType: s.databaseType?.backendValue ?? 'RELATIONAL',
        comfortLevel: s.databaseComfortLevel?.backendValue ?? 'BASIC_QUERIES',
        databasesKnown: s.databasesUsed,
      ),
      codingFrequency: s.codingFrequency?.backendValue ?? 'SOMETIMES',
      debuggingConfidence: s.debuggingConfidence?.backendValue ?? 'MEDIUM',
      problemSolvingArea: s.problemSolvingAreas.isNotEmpty
          ? s.problemSolvingAreas.first
          : 'DSA_BASICS',
    );

    final success = await ref
        .read(profileProvider.notifier)
        .submitProfile(profile);

    if (success && mounted) {
      context.go(AppRoutes.integrations);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(onboardingProvider);
    final profileState = ref.watch(profileProvider);

    final difficulty = s.skills.length >= 4
        ? 'Advanced Path'
        : 'Intermediate Path';

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            'Review & Confirm',
            style: GoogleFonts.lato(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).appBarTheme.titleTextStyle?.color,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StepHeader(currentStep: 8, title: 'Final Review'),
              const SizedBox(height: 24),

              // Error banner
              if (profileState.error != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          profileState.error!,
                          style: GoogleFonts.lato(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        color: Colors.red,
                        onPressed: () =>
                            ref.read(profileProvider.notifier).clearError(),
                      ),
                    ],
                  ),
                ),
              ],

              // Hero goal card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.brandGreen,
                      AppColors.brandGreen.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandGreen.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.flag_outlined,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Your Learning Goal',
                          style: GoogleFonts.lato(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.primaryGoal?.displayName ?? 'Not Set',
                      style: GoogleFonts.lato(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _pill(
                          s.timeline?.displayName ?? '—',
                          icon: Icons.access_time,
                        ),
                        _pill(difficulty, icon: Icons.trending_up),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Skills DNA
              if (s.skills.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.code,
                      color: AppColors.brandGreen,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Your Skills',
                      style: GoogleFonts.lato(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: Theme.of(context).colorScheme.onBackground,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: s.skills.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final skill = s.skills[i];
                      final progress = skill.level == ProficiencyLevel.beginner
                          ? 0.33
                          : skill.level == ProficiencyLevel.intermediate
                          ? 0.66
                          : 1.0;
                      return Container(
                        width: 180,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              skill.skill?.displayName ?? '—',
                              style: GoogleFonts.lato(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Spacer(),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                color: AppColors.brandGreen,
                                backgroundColor: Theme.of(context).dividerColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              skill.level?.displayName ?? '—',
                              style: GoogleFonts.lato(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brandGreen,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
              ],

              /// 🎓 Education Background (Step 0)
              _infoCard(
                icon: Icons.school_outlined,
                title: 'Education Background',
                onEdit: () {
                  ref
                      .read(onboardingProvider.notifier)
                      .goToStep(0, editMode: true);
                  // ✅ GoRouter: replace with profile flow
                  context.go(AppRoutes.profile);
                },
                children: [
                  _infoRow(
                    'Education Level',
                    s.educationLevel?.displayName ?? '—',
                  ),
                  _infoRow('Background', s.csBackground?.displayName ?? '—'),
                  if (s.coreSubjects.isNotEmpty)
                    _infoRow('Core Subjects', s.coreSubjects.join(', ')),
                ],
              ),

              /// 💻 Skills & Proficiency (Step 1)
              if (s.skills.isNotEmpty)
                _infoCard(
                  icon: Icons.code_outlined,
                  title: 'Skills & Proficiency',
                  onEdit: () {
                    ref
                        .read(onboardingProvider.notifier)
                        .goToStep(1, editMode: true);
                    // ✅ GoRouter
                    context.go(AppRoutes.profile);
                  },
                  children: s.skills.map((skill) {
                    return _infoRow(
                      skill.skill?.displayName ?? '—',
                      skill.level?.displayName ?? '—',
                    );
                  }).toList(),
                ),

              /// 🎯 Primary Goal & Timeline (Step 2)
              _infoCard(
                icon: Icons.flag_outlined,
                title: 'Primary Goal & Timeline',
                onEdit: () {
                  ref
                      .read(onboardingProvider.notifier)
                      .goToStep(2, editMode: true);
                  // ✅ GoRouter
                  context.go(AppRoutes.profile);
                },
                children: [
                  _infoRow('Primary Goal', s.primaryGoal?.displayName ?? '—'),
                  _infoRow('Timeline', s.timeline?.displayName ?? '—'),
                ],
              ),

              /// 💻 Tech Stack Knowledge (Step 3)
              if (s.techStack.isNotEmpty)
                _infoCard(
                  icon: Icons.computer_outlined,
                  title: 'Tech Stack Knowledge',
                  onEdit: () {
                    ref
                        .read(onboardingProvider.notifier)
                        .goToStep(3, editMode: true);
                    // ✅ GoRouter
                    context.go(AppRoutes.profile);
                  },
                  children: [
                    _infoRow('Frontend', s.techStack[0]),
                    _infoRow(
                      'Backend',
                      s.techStack.length > 1 ? s.techStack[1] : '—',
                    ),
                    _infoRow(
                      'API Knowledge',
                      s.techStack.length > 2 ? s.techStack[2] : '—',
                    ),
                  ],
                ),

              /// 🏗 Architecture Knowledge (Step 4)
              _infoCard(
                icon: Icons.architecture_outlined,
                title: 'Architecture Knowledge',
                onEdit: () {
                  ref
                      .read(onboardingProvider.notifier)
                      .goToStep(4, editMode: true);
                  // ✅ GoRouter
                  context.go(AppRoutes.profile);
                },
                children: [
                  _infoRow(
                    'Experience Level',
                    s.architectureLevel?.displayName ?? '—',
                  ),
                  if (s.familiarConcepts.isNotEmpty)
                    _infoRow('Known Concepts', s.familiarConcepts.join(', ')),
                ],
              ),

              /// 🗄 Database Experience (Step 5)
              _infoCard(
                icon: Icons.storage_outlined,
                title: 'Database Experience',
                onEdit: () {
                  ref
                      .read(onboardingProvider.notifier)
                      .goToStep(5, editMode: true);
                  // ✅ GoRouter
                  context.go(AppRoutes.profile);
                },
                children: [
                  _infoRow('Database Type', s.databaseType?.displayName ?? '—'),
                  _infoRow(
                    'Comfort Level',
                    s.databaseComfortLevel?.displayName ?? '—',
                  ),
                  if (s.databasesUsed.isNotEmpty)
                    _infoRow('Databases Used', s.databasesUsed.join(', ')),
                ],
              ),

              /// 🐞 Coding Practice (Step 6)
              _infoCard(
                icon: Icons.bug_report_outlined,
                title: 'Coding Practice',
                onEdit: () {
                  ref
                      .read(onboardingProvider.notifier)
                      .goToStep(6, editMode: true);
                  // ✅ GoRouter
                  context.go(AppRoutes.profile);
                },
                children: [
                  _infoRow(
                    'Coding Frequency',
                    s.codingFrequency?.displayName ?? '—',
                  ),
                  _infoRow(
                    'Debugging Confidence',
                    s.debuggingConfidence?.displayName ?? '—',
                  ),
                  if (s.problemSolvingAreas.isNotEmpty)
                    _infoRow('Focus Areas', s.problemSolvingAreas.join(', ')),
                ],
              ),

              const SizedBox(height: 24),

              // Confirmation checkbox
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.brandGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.brandGreen.withOpacity(0.3),
                  ),
                ),
                child: CheckboxListTile(
                  value: _confirmed,
                  onChanged: (v) => setState(() => _confirmed = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'I confirm that all the information provided is accurate',
                    style: GoogleFonts.lato(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  activeColor: AppColors.brandGreen,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),

              const SizedBox(height: 24),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: (_confirmed && !profileState.isLoading)
                      ? _submitProfile
                      : null,
                  child: profileState.isLoading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Submitting...',
                              style: GoogleFonts.lato(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.rocket_launch, size: 22),
                            const SizedBox(width: 12),
                            Text(
                              'Start My Learning Journey',
                              style: GoogleFonts.lato(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
