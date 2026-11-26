// ============================================================
// MODELS
// ============================================================

class UserProfile {
  final String name;
  final String email;
  final String goal; // weight_loss, muscle_gain, general_health, athletic
  final String dietaryPreference; // omnivore, vegetarian, vegan, gluten_free
  final int dailyCaloricGoal;
  final double weightKg;
  final double heightCm;
  final int age;
  final String activityLevel; // sedentary, light, moderate, active, very_active
  final String avatarUrl;

  const UserProfile({
    required this.name,
    required this.email,
    required this.goal,
    required this.dietaryPreference,
    required this.dailyCaloricGoal,
    required this.weightKg,
    required this.heightCm,
    required this.age,
    required this.activityLevel,
    this.avatarUrl = '',
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? goal,
    String? dietaryPreference,
    int? dailyCaloricGoal,
    double? weightKg,
    double? heightCm,
    int? age,
    String? activityLevel,
    String? avatarUrl,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      goal: goal ?? this.goal,
      dietaryPreference: dietaryPreference ?? this.dietaryPreference,
      dailyCaloricGoal: dailyCaloricGoal ?? this.dailyCaloricGoal,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      age: age ?? this.age,
      activityLevel: activityLevel ?? this.activityLevel,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'goal': goal,
        'dietaryPreference': dietaryPreference,
        'dailyCaloricGoal': dailyCaloricGoal,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'age': age,
        'activityLevel': activityLevel,
        'avatarUrl': avatarUrl,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        name: map['name'] ?? 'User',
        email: map['email'] ?? '',
        goal: map['goal'] ?? 'general_health',
        dietaryPreference: map['dietaryPreference'] ?? 'omnivore',
        dailyCaloricGoal: map['dailyCaloricGoal'] ?? 2000,
        weightKg: (map['weightKg'] ?? 70.0).toDouble(),
        heightCm: (map['heightCm'] ?? 170.0).toDouble(),
        age: map['age'] ?? 25,
        activityLevel: map['activityLevel'] ?? 'moderate',
        avatarUrl: map['avatarUrl'] ?? '',
      );

  // Default/generic profile
  factory UserProfile.defaultProfile() => const UserProfile(
        name: 'Elena Rodriguez',
        email: 'elena.r@example.com',
        goal: 'muscle_gain',
        dietaryPreference: 'plant_based',
        dailyCaloricGoal: 1850,
        weightKg: 65,
        heightCm: 168,
        age: 28,
        activityLevel: 'active',
        avatarUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuCzuMk0Iy69WhOLMrjBx4bprDEH_--0EILxL1k8i19mEQ-ziwiTNoFTCCAgppcOFXTuXD2ftZLNSnaIMn_C5Qc-EpUfFnawE7QF7YgP0fs3QqzX4SbM0Kln9vZSO-LjqmpkS9V6mnsfv3fMD6T5jT8T_CLHhN6c__4O_uxt_QCTNy7UeaTgLTfl_qQ_Fz3CMFGhM5gMtmFyOs6iVPMsoOl_ozN6vFAVzXVSyikyhWBl5RJL1uM7PR-O5w_NOOfNiLTiFePiZ9zo4w',
      );
}

// ============================================================

class NutritionInfo {
  final String foodName;
  final int calories;
  final double protein;
  final double carbs;
  final double fats;
  final double fiber;
  final double sugar;
  final double sodium;
  final String nutriScore; // A+, A, B, C, D, E
  final List<String> tags; // HIGH_PROTEIN, LOW_CARBS, etc.
  final String aiSummary;
  final String healthInsight;
  final List<String> ingredients;
  final List<AlternativeSuggestion> alternatives;
  final Map<String, double> vitamins;
  final String servingSize;
  final bool isProcessed;

  const NutritionInfo({
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.fiber,
    required this.sugar,
    required this.sodium,
    required this.nutriScore,
    required this.tags,
    required this.aiSummary,
    required this.healthInsight,
    required this.ingredients,
    required this.alternatives,
    required this.vitamins,
    required this.servingSize,
    this.isProcessed = false,
  });
}

class AlternativeSuggestion {
  final String name;
  final String reason;
  final int calorieDiff;
  final String icon;

  const AlternativeSuggestion({
    required this.name,
    required this.reason,
    required this.calorieDiff,
    required this.icon,
  });
}

// ============================================================

class ChatMessage {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final NutritionInfo? nutritionCard; // if AI returns a nutrition card
  final bool isLoading;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.nutritionCard,
    this.isLoading = false,
  });

  ChatMessage copyWith({
    String? content,
    bool? isLoading,
    NutritionInfo? nutritionCard,
  }) {
    return ChatMessage(
      id: id,
      content: content ?? this.content,
      isUser: isUser,
      timestamp: timestamp,
      nutritionCard: nutritionCard ?? this.nutritionCard,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// ============================================================

class RecentScan {
  final String id;
  final String foodName;
  final int calories;
  final String mealType; // BREAKFAST, LUNCH, DINNER, SNACK
  final String imageUrl;
  final DateTime scannedAt;
  final String badge; // Metabolic Match, Perfect Pairing, etc.
  final NutritionInfo? fullInfo;

  const RecentScan({
    required this.id,
    required this.foodName,
    required this.calories,
    required this.mealType,
    required this.imageUrl,
    required this.scannedAt,
    required this.badge,
    this.fullInfo,
  });
}

// Static demo data
class DemoData {
  static final List<RecentScan> recentScans = [
    RecentScan(
      id: '1',
      foodName: 'Salmon Poke Bowl',
      calories: 520,
      mealType: 'LUNCH',
      imageUrl:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=200&h=200&fit=crop',
      scannedAt: DateTime.now().subtract(const Duration(hours: 2)),
      badge: 'Metabolic Match',
      fullInfo: NutritionInfo(
        foodName: 'Wild Salmon Poke Bowl',
        calories: 485,
        protein: 32,
        carbs: 24,
        fats: 18,
        fiber: 4,
        sugar: 3,
        sodium: 620,
        nutriScore: 'A+',
        tags: ['HIGH PROTEIN', 'LOW CARBS', 'HEART HEALTHY'],
        aiSummary:
            'Excellent choice! This meal is exceptionally rich in Omega-3 fatty acids and high-quality protein, ideal for muscle recovery.',
        healthInsight:
            'This meal hits the perfect balance for a post-workout dinner. Consider adding a squeeze of fresh lemon to help with the absorption of the minerals found in the greens.',
        ingredients: ['Salmon', 'Brown Rice', 'Edamame', 'Avocado', 'Cucumber', 'Sesame'],
        alternatives: [
          AlternativeSuggestion(
            name: 'Tuna Poke Bowl',
            reason: 'Lower in fat, similar protein',
            calorieDiff: -45,
            icon: '🐟',
          ),
          AlternativeSuggestion(
            name: 'Tofu Poke Bowl',
            reason: 'Plant-based option, fiber-rich',
            calorieDiff: -120,
            icon: '🌱',
          ),
        ],
        vitamins: {
          'VIT D': 85,
          'B12': 42,
          'MAGNESIUM': 31,
          'SODIUM': 12,
        },
        servingSize: '1 bowl (380g)',
      ),
    ),
    RecentScan(
      id: '2',
      foodName: 'Walnut Green Salad',
      calories: 210,
      mealType: 'APPETIZER',
      imageUrl:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=200&h=200&fit=crop',
      scannedAt: DateTime.now().subtract(const Duration(hours: 5)),
      badge: 'Perfect Pairing',
    ),
    RecentScan(
      id: '3',
      foodName: 'Avocado Toast',
      calories: 340,
      mealType: 'BREAKFAST',
      imageUrl:
          'https://images.unsplash.com/photo-1603046891726-36bfd957e0bf?w=200&h=200&fit=crop',
      scannedAt: DateTime.now().subtract(const Duration(hours: 8)),
      badge: 'Nutrient Dense',
    ),
  ];
}
