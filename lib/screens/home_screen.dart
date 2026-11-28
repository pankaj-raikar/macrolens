import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/widgets.dart';
import 'nutrition_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;

    return Scaffold(
      backgroundColor: NutriColors.surface,
      appBar: AppBar(
        toolbarHeight: 72,
        backgroundColor: NutriColors.surface,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: const Icon(Icons.menu_rounded, color: NutriColors.primary),
            onPressed: () {},
          ),
        ),
        title: Text(
          'MacroLens',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: NutriColors.primary,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: user.avatarUrl.isNotEmpty
                  ? NetworkImage(user.avatarUrl)
                  : null,
              backgroundColor: NutriColors.surfaceContainerHighest,
              child: user.avatarUrl.isEmpty
                  ? const Icon(Icons.person_rounded,
                      color: NutriColors.onSurfaceVariant)
                  : null,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => await Future.delayed(const Duration(seconds: 1)),
        color: NutriColors.primary,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              _buildGreeting(user, state).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 20),

              // Daily Intake Bento
              _buildDailyIntakeBento(state).animate().fadeIn(delay: 150.ms),
              const SizedBox(height: 16),

              // Macros Card
              _buildMacrosCard(state).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 20),

              // Quick Actions
              _buildQuickActions(context).animate().fadeIn(delay: 250.ms),
              const SizedBox(height: 24),

              // Recent Scans
              SectionHeader(
                title: 'Recent Scans',
                action: 'View Archive',
                onAction: () {},
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 12),

              ...state.recentScans.take(3).map((scan) => RecentScanTile(
                scan: scan,
                onTap: () {
                  if (scan.fullInfo != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            NutritionDetailScreen(info: scan.fullInfo!),
                      ),
                    );
                  }
                },
              )),

              const SizedBox(height: 20),

              // Weekly Insight Banner
              _buildInsightBanner().animate().fadeIn(delay: 400.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting(UserProfile user, AppState state) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: NutriColors.onSurface,
              letterSpacing: -1,
              height: 1.1,
            ),
            children: [
              TextSpan(text: '$greeting,\n'),
              TextSpan(
                text: '${user.name.split(' ')[0]}.',
                style: TextStyle(color: NutriColors.primary, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your metabolic fuel is at ${(state.metabolicFuelPercent * 100).round()}% capacity.',
          style: GoogleFonts.manrope(
            fontSize: 14,
            color: NutriColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildDailyIntakeBento(AppState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: NutriColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY INTAKE',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: NutriColors.onSurfaceVariant,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                    children: [
                      TextSpan(
                        text: '${state.todayCalories}',
                        style: const TextStyle(
                          fontSize: 42,
                          color: NutriColors.onSurface,
                        ),
                      ),
                      TextSpan(
                        text: ' kc',
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: NutriColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${state.caloriesRemaining} kcal remaining',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    color: NutriColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: NutriColors.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.water_drop_rounded,
                    color: NutriColors.primary, size: 28),
                const SizedBox(height: 4),
                Text(
                  '${state.hydrationLiters}L',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: NutriColors.primary,
                  ),
                ),
                Text(
                  'HYDRATION',
                  style: GoogleFonts.manrope(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: NutriColors.onPrimaryContainer,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacrosCard(AppState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: NutriColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Macronutrients',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(Icons.show_chart_rounded,
                  color: NutriColors.onSurfaceVariant, size: 20),
            ],
          ),
          Text(
            'Balanced according to your goals',
            style: GoogleFonts.manrope(
              fontSize: 12,
              color: NutriColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          MacroBar(
            label: 'Protein',
            value: state.todayProtein,
            goal: state.todayProteinGoal,
            color: NutriColors.primary,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MacroBar(
                  label: 'Carbs',
                  value: state.todayCarbs,
                  goal: state.todayCarbsGoal,
                  color: NutriColors.error,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: MacroBar(
                  label: 'Fats',
                  value: state.todayFats,
                  goal: state.todayFatsGoal,
                  color: NutriColors.tertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Icons.document_scanner_rounded,
            label: 'Scan\nFood',
            bgColor: NutriColors.primary,
            textColor: Colors.white,
            onTap: () {
              // Nav handled by parent via bottom nav
              DefaultTabController.of(context);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Dietitian',
            bgColor: NutriColors.surfaceContainerHighest,
            textColor: NutriColors.onSurface,
            onTap: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildInsightBanner() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=600&h=300&fit=crop',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.7),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'WEEKLY INSIGHT',
              style: GoogleFonts.manrope(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Colors.white60,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Mastering Meal\nTransparency.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.5,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Read how scanning your daily meals improves glucose stability.',
              style: GoogleFonts.manrope(
                fontSize: 11,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color textColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: textColor, size: 22),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: textColor,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
