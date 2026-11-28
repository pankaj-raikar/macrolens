import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _pageController = PageController();
  int _currentStep = 0;

  // Collected values
  String _name = '';
  String _goal = '';
  String _dietaryPref = '';
  int _age = 25;
  double _weightKg = 70;
  double _heightCm = 170;
  String _activityLevel = '';

  void _next() {
    if (_currentStep < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
      setState(() => _currentStep++);
    } else {
      _finish();
    }
  }

  void _back() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
      setState(() => _currentStep--);
    }
  }

  void _finish() {
    final profile = UserProfile(
      name: _name.isNotEmpty ? _name : 'Health Explorer',
      email: 'user@macrolens.app',
      goal: _goal.isNotEmpty ? _goal : 'general_health',
      dietaryPreference: _dietaryPref.isNotEmpty ? _dietaryPref : 'omnivore',
      dailyCaloricGoal: _calcCaloricGoal(),
      weightKg: _weightKg,
      heightCm: _heightCm,
      age: _age,
      activityLevel: _activityLevel.isNotEmpty ? _activityLevel : 'moderate',
      avatarUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCzuMk0Iy69WhOLMrjBx4bprDEH_--0EILxL1k8i19mEQ-ziwiTNoFTCCAgppcOFXTuXD2ftZLNSnaIMn_C5Qc-EpUfFnawE7QF7YgP0fs3QqzX4SbM0Kln9vZSO-LjqmpkS9V6mnsfv3fMD6T5jT8T_CLHhN6c__4O_uxt_QCTNy7UeaTgLTfl_qQ_Fz3CMFGhM5gMtmFyOs6iVPMsoOl_ozN6vFAVzXVSyikyhWBl5RJL1uM7PR-O5w_NOOfNiLTiFePiZ9zo4w',
    );
    context.read<AppState>().completeOnboarding(profile);
  }

  int _calcCaloricGoal() {
    // Mifflin-St Jeor BMR (generic)
    final bmr = 10 * _weightKg + 6.25 * _heightCm - 5 * _age + 5;
    final multiplier = {
      'sedentary': 1.2,
      'light': 1.375,
      'moderate': 1.55,
      'active': 1.725,
      'very_active': 1.9,
    }[_activityLevel] ?? 1.55;
    return (bmr * multiplier).round();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NutriColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            // Steps
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _Step1Welcome(
                    name: _name,
                    onNameChanged: (v) => setState(() => _name = v),
                  ),
                  _Step2Goal(
                    selected: _goal,
                    onSelect: (v) => setState(() => _goal = v),
                  ),
                  _Step3Diet(
                    selected: _dietaryPref,
                    onSelect: (v) => setState(() => _dietaryPref = v),
                  ),
                  _Step4Body(
                    age: _age,
                    weight: _weightKg,
                    height: _heightCm,
                    onAgeChanged: (v) => setState(() => _age = v),
                    onWeightChanged: (v) => setState(() => _weightKg = v),
                    onHeightChanged: (v) => setState(() => _heightCm = v),
                  ),
                  _Step5Activity(
                    selected: _activityLevel,
                    onSelect: (v) => setState(() => _activityLevel = v),
                  ),
                ],
              ),
            ),
            // Action buttons
            _buildActionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (_currentStep > 0)
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: NutriColors.primary),
                  onPressed: _back,
                )
              else
                const SizedBox(width: 48),
              Text(
                'MacroLens',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: NutriColors.primary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 16),
          // Progress
          Row(
            children: [
              Text(
                'STEP ${(_currentStep + 1).toString().padLeft(2, '0')} OF 05',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: NutriColors.primary,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Text(
                '${((_currentStep + 1) / 5 * 100).round()}%',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: NutriColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / 5,
              backgroundColor: NutriColors.surfaceContainerHighest,
              valueColor: const AlwaysStoppedAnimation(NutriColors.primary),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            NutriColors.surface.withOpacity(0),
            NutriColors.surface,
          ],
        ),
      ),
      child: Row(
        children: [
          if (_currentStep < 4)
            Expanded(
              child: OutlinedButton(
                onPressed: _next,
                style: OutlinedButton.styleFrom(
                  foregroundColor: NutriColors.onSurfaceVariant,
                  side: BorderSide(
                      color: NutriColors.outlineVariant.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Skip',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          if (_currentStep < 4) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _next,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _currentStep == 4 ? 'Get Started!' : 'Continue',
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// STEP 1: Welcome + Name
// ============================================================
class _Step1Welcome extends StatelessWidget {
  final String name;
  final ValueChanged<String> onNameChanged;

  const _Step1Welcome({required this.name, required this.onNameChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'Welcome to\nMacroLens.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              color: NutriColors.onSurface,
              letterSpacing: -1.5,
              height: 1.1,
            ),
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          Text(
            'Your smart nutrition companion. Scan food labels, understand complex ingredients, and eat better every day.',
            style: GoogleFonts.manrope(
              fontSize: 16,
              color: NutriColors.onSurfaceVariant,
              height: 1.6,
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 32),
          // Hero illustration placeholder
          Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  NutriColors.primaryContainer.withOpacity(0.4),
                  NutriColors.tertiaryContainer.withOpacity(0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.document_scanner_rounded,
                    size: 64, color: NutriColors.primary),
                const SizedBox(height: 8),
                Text(
                  'Scan • Understand • Eat Better',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: NutriColors.primary,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.9, 0.9)),
          const SizedBox(height: 32),
          Text(
            "What's your name?",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: NutriColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: name,
            onChanged: onNameChanged,
            decoration: const InputDecoration(
              hintText: 'Enter your first name',
              prefixIcon: Icon(Icons.person_outline_rounded,
                  color: NutriColors.onSurfaceVariant),
            ),
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }
}

// ============================================================
// STEP 2: Goal
// ============================================================
class _Step2Goal extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _Step2Goal({required this.selected, required this.onSelect});

  static const _options = [
    {
      'value': 'weight_loss',
      'icon': Icons.monitor_weight_outlined,
      'title': 'Weight Loss',
      'desc': 'Sustainable calorie management & nutrient density focus.',
    },
    {
      'value': 'muscle_gain',
      'icon': Icons.fitness_center_rounded,
      'title': 'Muscle Gain',
      'desc': 'Protein-optimized targets and progressive intake tracking.',
    },
    {
      'value': 'general_health',
      'icon': Icons.spa_outlined,
      'title': 'General Health',
      'desc': 'Balanced micronutrients and consistent energy levels.',
    },
    {
      'value': 'athletic',
      'icon': Icons.bolt_rounded,
      'title': 'Athletic Performance',
      'desc': 'Fueled workouts and rapid recovery nutrition strategies.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Your Focus',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'What is your primary goal for the next 90 days?',
            style: GoogleFonts.manrope(
              fontSize: 15,
              color: NutriColors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          ...List.generate(_options.length, (i) {
            final opt = _options[i];
            final isSelected = selected == opt['value'];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _GoalCard(
                option: opt,
                isSelected: isSelected,
                onTap: () => onSelect(opt['value'] as String),
              ).animate(delay: (i * 80).ms).fadeIn().slideY(begin: 0.1, end: 0),
            );
          }),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final Map<String, dynamic> option;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalCard({required this.option, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isSelected ? NutriColors.primary : NutriColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? NutriColors.primaryContainer.withOpacity(0.5)
                  : Colors.transparent,
              width: isSelected ? 3 : 0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: NutriColors.primary.withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : NutriColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  option['icon'] as IconData,
                  color: isSelected ? Colors.white : NutriColors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option['title'] as String,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : NutriColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      option['desc'] as String,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: isSelected
                            ? Colors.white.withOpacity(0.8)
                            : NutriColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// STEP 3: Dietary Preference
// ============================================================
class _Step3Diet extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _Step3Diet({required this.selected, required this.onSelect});

  static const _options = [
    {'value': 'omnivore', 'icon': '🍽️', 'title': 'No Restrictions', 'desc': 'I eat everything'},
    {'value': 'vegetarian', 'icon': '🥕', 'title': 'Vegetarian', 'desc': 'No meat, but dairy & eggs OK'},
    {'value': 'vegan', 'icon': '🌱', 'title': 'Vegan', 'desc': 'Plant-based only'},
    {'value': 'gluten_free', 'icon': '🌾', 'title': 'Gluten-Free', 'desc': 'Avoiding gluten'},
    {'value': 'keto', 'icon': '🥑', 'title': 'Keto / Low Carb', 'desc': 'High fat, very low carbs'},
    {'value': 'plant_based', 'icon': '🥗', 'title': 'Plant-Based', 'desc': 'Mostly plants, flexible'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Dietary Style',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'How do you eat? We\'ll customize your food insights.',
            style: GoogleFonts.manrope(
              fontSize: 15,
              color: NutriColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _options.map((opt) {
              final isSelected = selected == opt['value'];
              return GestureDetector(
                onTap: () => onSelect(opt['value']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? NutriColors.primaryContainer
                        : NutriColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? NutriColors.primary
                          : NutriColors.outlineVariant.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(opt['icon']!, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt['title']!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? NutriColors.onPrimaryContainer
                                  : NutriColors.onSurface,
                            ),
                          ),
                          Text(
                            opt['desc']!,
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              color: NutriColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// STEP 4: Body Metrics
// ============================================================
class _Step4Body extends StatelessWidget {
  final int age;
  final double weight;
  final double height;
  final ValueChanged<int> onAgeChanged;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<double> onHeightChanged;

  const _Step4Body({
    required this.age,
    required this.weight,
    required this.height,
    required this.onAgeChanged,
    required this.onWeightChanged,
    required this.onHeightChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Your Body',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Help us calculate your perfect caloric needs.',
            style: GoogleFonts.manrope(
                fontSize: 15, color: NutriColors.onSurfaceVariant),
          ),
          const SizedBox(height: 32),
          _SliderField(
            label: 'Age',
            value: age.toDouble(),
            min: 15,
            max: 80,
            unit: 'yrs',
            onChanged: (v) => onAgeChanged(v.round()),
          ),
          const SizedBox(height: 24),
          _SliderField(
            label: 'Weight',
            value: weight,
            min: 35,
            max: 200,
            unit: 'kg',
            onChanged: onWeightChanged,
          ),
          const SizedBox(height: 24),
          _SliderField(
            label: 'Height',
            value: height,
            min: 140,
            max: 220,
            unit: 'cm',
            onChanged: onHeightChanged,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: NutriColors.tertiaryContainer.withOpacity(0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: NutriColors.tertiary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'We use this to calculate your BMR and suggest accurate daily calorie targets.',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      color: NutriColors.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderField extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final String unit;
  final ValueChanged<double> onChanged;

  const _SliderField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: NutriColors.onSurfaceVariant,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: NutriColors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${value.round()} $unit',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: NutriColors.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: NutriColors.primary,
            inactiveTrackColor: NutriColors.surfaceContainerHighest,
            thumbColor: NutriColors.primary,
            overlayColor: NutriColors.primary.withOpacity(0.1),
            trackHeight: 4,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// STEP 5: Activity Level
// ============================================================
class _Step5Activity extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _Step5Activity({required this.selected, required this.onSelect});

  static const _options = [
    {
      'value': 'sedentary',
      'icon': Icons.chair_rounded,
      'title': 'Sedentary',
      'desc': 'Little or no exercise',
      'multiplier': '×1.2',
    },
    {
      'value': 'light',
      'icon': Icons.directions_walk_rounded,
      'title': 'Lightly Active',
      'desc': 'Light exercise 1-3 days/week',
      'multiplier': '×1.375',
    },
    {
      'value': 'moderate',
      'icon': Icons.directions_bike_rounded,
      'title': 'Moderately Active',
      'desc': 'Moderate exercise 3-5 days/week',
      'multiplier': '×1.55',
    },
    {
      'value': 'active',
      'icon': Icons.fitness_center_rounded,
      'title': 'Very Active',
      'desc': 'Hard exercise 6-7 days/week',
      'multiplier': '×1.725',
    },
    {
      'value': 'very_active',
      'icon': Icons.sports_outlined,
      'title': 'Athlete',
      'desc': 'Very hard exercise, physical job',
      'multiplier': '×1.9',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Activity Level',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'How active are you on a typical week?',
            style: GoogleFonts.manrope(
                fontSize: 15, color: NutriColors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          ..._options.map((opt) {
            final isSelected = selected == opt['value'];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => onSelect(opt['value'] as String),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? NutriColors.primary
                        : NutriColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        opt['icon'] as IconData,
                        color: isSelected
                            ? Colors.white
                            : NutriColors.onSurfaceVariant,
                        size: 24,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt['title'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : NutriColors.onSurface,
                              ),
                            ),
                            Text(
                              opt['desc'] as String,
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                color: isSelected
                                    ? Colors.white.withOpacity(0.75)
                                    : NutriColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.2)
                              : NutriColors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          opt['multiplier'] as String,
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : NutriColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
