import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class GeminiService {
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _model = 'models/gemini-3.5-flash-lite';
  static const _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';

  static void _ensureApiKey() {
    if (_apiKey.isEmpty) {
      throw StateError(
        'GEMINI_API_KEY is not configured. Run with --dart-define=GEMINI_API_KEY=<your_key>.',
      );
    }
  }

  // ──────────────────────────────────────────────
  // IMAGE ANALYSIS
  // ──────────────────────────────────────────────
  static Future<NutritionInfo> analyzeFoodImage({
    required Uint8List imageBytes,
    required UserProfile user,
    String? barcodeData,
  }) async {
    final body = {
      'contents': [
        {
          'parts': [
            {'text': _buildImagePrompt(user, barcodeData: barcodeData)},
            {
              'inline_data': {
                'mime_type': 'image/jpeg',
                'data': base64Encode(imageBytes),
              }
            }
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.1,
        'maxOutputTokens': 2048,
      }
    };

    return _callGeminiAndParse(body);
  }

  // ──────────────────────────────────────────────
  // TEXT ANALYSIS
  // ──────────────────────────────────────────────
  static Future<NutritionInfo> analyzeFoodText({
    required String foodDescription,
    required UserProfile user,
  }) async {
    final body = {
      'contents': [
        {
          'parts': [
            {
              'text': '''
${_buildBasePrompt(user)}

Food: "$foodDescription"

${_buildJsonInstructions()}
'''
            }
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.2,
        'maxOutputTokens': 2048,
      }
    };

    return _callGeminiAndParse(body);
  }

  // ──────────────────────────────────────────────
  // CORE GEMINI CALL (FIXED)
  // ──────────────────────────────────────────────
  static Future<NutritionInfo> _callGeminiAndParse(
      Map<String, dynamic> body) async {
    _ensureApiKey();
    final response = await http.post(
      Uri.parse('$_baseUrl/$_model:generateContent?key=$_apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini API error: ${response.body}');
    }

    final data = jsonDecode(response.body);

    final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';

    if (text.isEmpty) {
      throw Exception('Empty response from Gemini');
    }

    // 🔥 FIX: robust JSON extraction (same as your Python logic)
    String cleaned = text
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');

    if (start != -1 && end != -1 && end > start) {
      cleaned = cleaned.substring(start, end + 1);
    }

    try {
      final jsonMap = jsonDecode(cleaned);
      return _parseNutritionJson(jsonMap);
    } catch (e) {
      // 🔥 fallback instead of crash
      return NutritionInfo(
        foodName: "Unknown Food",
        servingSize: "1 serving",
        calories: 0,
        protein: 0,
        carbs: 0,
        fats: 0,
        fiber: 0,
        sugar: 0,
        sodium: 0,
        nutriScore: "C",
        tags: [],
        aiSummary: "Could not analyze properly. Try again.",
        healthInsight: "Make sure image is clear.",
        ingredients: [],
        alternatives: [],
        vitamins: {},
        isProcessed: false,
      );
    }
  }

// ──────────────────────────────────────────────
// CHAT (RESTORED)
// ──────────────────────────────────────────────
  static Future<String> chat({
    required List<Map<String, String>> history,
    required String message,
    required UserProfile user,
    NutritionInfo? currentFood,
  }) async {
    final systemContext = '''
You are MacroLens AI, a helpful nutrition assistant.

User:
- Name: ${user.name}
- Goal: ${user.goal}
- Calories: ${user.dailyCaloricGoal}

${currentFood != null ? 'Food: ${currentFood.foodName}' : ''}
''';

    final contents = [
      {
        'role': 'user',
        'parts': [{'text': systemContext}]
      },
      {
        'role': 'model',
        'parts': [
          {'text': 'Got it. Ready to help.'}
        ]
      },
      ...history.map((h) => {
        'role': h['role'],
        'parts': [
          {'text': h['content']}
        ]
      }),
      {
        'role': 'user',
        'parts': [
          {'text': message}
        ]
      }
    ];

    final body = {
      'contents': contents,
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 1024,
      }
    };

    _ensureApiKey();
    final response = await http.post(
      Uri.parse('$_baseUrl/$_model:generateContent?key=$_apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception('Chat error: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return data['candidates'][0]['content']['parts'][0]['text'] ?? '';
  }
  // ──────────────────────────────────────────────
  // PROMPTS
  // ──────────────────────────────────────────────
  static String _buildBasePrompt(UserProfile user) => '''
You are a nutrition AI.

User:
Goal: ${user.goal}
Calories: ${user.dailyCaloricGoal}
''';

  static String _buildImagePrompt(UserProfile user,
      {String? barcodeData}) =>
      '''
${_buildBasePrompt(user)}

Analyze this food image.

${barcodeData != null ? 'Barcode: $barcodeData' : ''}

Return ONLY valid JSON.

${_buildJsonInstructions()}
''';

  static String _buildJsonInstructions() => '''
STRICT RULES:
- ONLY JSON
- NO markdown
- NO explanation
- VALID JSON ONLY

{
  "foodName": "",
  "servingSize": "",
  "calories": 0,
  "protein": 0,
  "carbs": 0,
  "fats": 0,
  "fiber": 0,
  "sugar": 0,
  "sodium": 0,
  "nutriScore": "A",
  "tags": [],
  "aiSummary": "",
  "healthInsight": "",
  "ingredients": [],
  "isProcessed": false,
  "vitamins": {},
  "alternatives": []
}
''';

  // ──────────────────────────────────────────────
  // PARSER (UNCHANGED SAFE)
  // ──────────────────────────────────────────────
  static NutritionInfo _parseNutritionJson(Map<String, dynamic> json) {
    return NutritionInfo(
      foodName: json['foodName'] ?? 'Unknown',
      servingSize: json['servingSize'] ?? '',
      calories: (json['calories'] ?? 0).toInt(),
      protein: (json['protein'] ?? 0).toDouble(),
      carbs: (json['carbs'] ?? 0).toDouble(),
      fats: (json['fats'] ?? 0).toDouble(),
      fiber: (json['fiber'] ?? 0).toDouble(),
      sugar: (json['sugar'] ?? 0).toDouble(),
      sodium: (json['sodium'] ?? 0).toDouble(),
      nutriScore: json['nutriScore'] ?? 'C',
      tags: List<String>.from(json['tags'] ?? []),
      aiSummary: json['aiSummary'] ?? '',
      healthInsight: json['healthInsight'] ?? '',
      ingredients: List<String>.from(json['ingredients'] ?? []),
      alternatives: [],
      vitamins: {},
      isProcessed: json['isProcessed'] ?? false,
    );
  }
}