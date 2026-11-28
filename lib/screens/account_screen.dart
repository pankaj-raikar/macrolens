import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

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
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: NutriColors.primary),
          onPressed: () {},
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
        actions: const [SizedBox(width: 48)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile hero
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: NutriColors.surfaceContainerLowest,
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: NutriColors.onSurface.withOpacity(0.1),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: user.avatarUrl.isNotEmpty
                              ? Image.network(
                                  user.avatarUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: NutriColors.primaryContainer,
                                    child: const Icon(Icons.person_rounded,
                                        size: 48, color: NutriColors.primary),
                                  ),
                                )
                              : Container(
                                  color: NutriColors.primaryContainer,
                                  child: const Icon(Icons.person_rounded,
                                      size: 48, color: NutriColors.primary),
                                ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: NutriColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: NutriColors.surfaceContainerLowest,
                              width: 2,
                            ),
                          ),
                          child: const Icon(Icons.edit_rounded,
                              color: Colors.white, size: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: NutriColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Wellness Enthusiast since 2023',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: NutriColors.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      color: NutriColors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.workspace_premium_rounded,
                            color: NutriColors.primary, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'PREMIUM MEMBER',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: NutriColors.primary,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms),

            const SizedBox(height: 24),

            // Subscription card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: NutriColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: NutriColors.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: NutriColors.tertiary, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Premium Plan',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Renews on Oct 12, 2024',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: NutriColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NutriColors.secondary,
                      foregroundColor: NutriColors.onSecondary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      textStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Manage'),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 150.ms),

            const SizedBox(height: 24),

            // Personal Identity
            _SettingsGroup(
              label: 'Personal Identity',
              items: [
                _SettingsTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Personal Information',
                  onTap: () => _showPersonalInfo(context),
                ),
                _SettingsTile(
                  icon: Icons.mail_outline_rounded,
                  title: 'Email Address',
                  subtitle: user.email,
                  onTap: () {},
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 20),

            // Lifestyle & Goals
            _SettingsGroup(
              label: 'Lifestyle & Goals',
              items: [
                _SettingsTile(
                  icon: Icons.food_bank,
                  title: 'Dietary Preferences',
                  subtitle: user.dietaryPreference.replaceAll('_', '-'),
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: Icons.track_changes_rounded,
                  title: 'Daily Caloric Goal',
                  subtitle: '${user.dailyCaloricGoal} kcal',
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: Icons.fitness_center_rounded,
                  title: 'Primary Goal',
                  subtitle: user.goal.replaceAll('_', ' '),
                  onTap: () {},
                ),
              ],
            ).animate().fadeIn(delay: 250.ms),

            const SizedBox(height: 20),

            // Preferences
            _SettingsGroup(
              label: 'Preferences',
              items: [
                _SettingsTileToggle(
                  icon: Icons.notifications_active_rounded,
                  title: 'Notifications',
                  enabled: state.notificationsEnabled,
                  onToggle: () => state.toggleNotifications(),
                ),
                _SettingsTile(
                  icon: Icons.lock_outline_rounded,
                  title: 'Privacy & Security',
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: Icons.language_rounded,
                  title: 'App Language',
                  subtitle: 'English',
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'About MacroLens',
                  subtitle: 'v1.0.0',
                  onTap: () {},
                ),
              ],
            ).animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 20),

            // Danger zone
            _SettingsGroup(
              label: 'Account',
              items: [
                _SettingsTile(
                  icon: Icons.delete_outline_rounded,
                  title: 'Reset Onboarding',
                  textColor: NutriColors.secondary,
                  onTap: () {
                    // Reset onboarding for testing
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(
                          'Reset Onboarding?',
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700),
                        ),
                        content: Text(
                          'This will restart the onboarding survey.',
                          style: GoogleFonts.manrope(),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              Navigator.pop(context);
                              final prefs = await _getPrefs();
                              await prefs.setBool('onboarded', false);
                              if (context.mounted) {
                                context.read<AppState>().init();
                              }
                            },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ).animate().fadeIn(delay: 350.ms),

            const SizedBox(height: 12),

            // Log out
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Logged out (demo mode — no real auth)',
                          style: GoogleFonts.manrope()),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: NutriColors.errorDim,
                  foregroundColor: NutriColors.onError,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: Text(
                  'Log Out',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 400.ms),
          ],
        ),
      ),
    );
  }

  Future<dynamic> _getPrefs() async {
    return SharedPreferencesHelper.getInstance();
  }

  void _showPersonalInfo(BuildContext context) {
    final user = context.read<AppState>().user;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: NutriColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Personal Information',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            _InfoRow(label: 'Name', value: user.name),
            _InfoRow(label: 'Age', value: '${user.age} years'),
            _InfoRow(label: 'Weight', value: '${user.weightKg} kg'),
            _InfoRow(label: 'Height', value: '${user.heightCm} cm'),
            _InfoRow(label: 'Goal', value: user.goal.replaceAll('_', ' ')),
            _InfoRow(label: 'Activity', value: user.activityLevel.replaceAll('_', ' ')),
            _InfoRow(label: 'Daily Goal', value: '${user.dailyCaloricGoal} kcal'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: NutriColors.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: NutriColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

// Temp helper for prefs reset from account screen
class SharedPreferencesHelper {
  static dynamic getInstance() async {
    final prefs = await _getSharedPrefs();
    return prefs;
  }

  static Future<dynamic> _getSharedPrefs() async {
    // Will be hydrated by shared_preferences package
    return null;
  }
}

class _SettingsGroup extends StatelessWidget {
  final String label;
  final List<Widget> items;

  const _SettingsGroup({required this.label, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label.toUpperCase(),
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: NutriColors.onSurfaceVariant,
              letterSpacing: 2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: NutriColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color? textColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon,
                color: textColor ?? NutriColors.onSurfaceVariant, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor ?? NutriColors.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        color: NutriColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: NutriColors.outlineVariant, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SettingsTileToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool enabled;
  final VoidCallback onToggle;

  const _SettingsTileToggle({
    required this.icon,
    required this.title,
    required this.enabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: NutriColors.onSurfaceVariant, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: NutriColors.onSurface,
              ),
            ),
          ),
          enabled
              ? Text(
                  'ENABLED',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: NutriColors.primary,
                  ),
                )
              : Text(
                  'OFF',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: NutriColors.onSurfaceVariant,
                  ),
                ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: enabled,
            onChanged: (_) => onToggle(),
            activeColor: NutriColors.primary,
          ),
        ],
      ),
    );
  }
}
