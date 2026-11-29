# MacroLens

**AI-powered food photo and nutrition analysis mobile application built with Flutter, Provider state management, and Google Gemini multimodal REST APIs.**

---

## Architecture & Technical Highlights

MacroLens follows a clean, client-side layered architecture separating presentation, reactive state, external AI inference, and domain models:

- **Multimodal Food Analysis (`GeminiService`)**: Encodes camera/gallery JPEG images to Base64 and dispatches structured JSON-prompted requests to Google Gemini's `generateContent` endpoint, extracting macros, micronutrients, Nutri-Score, ingredients, and health insights with resilient JSON-fence stripping and fallback recovery.
- **Context-Aware Nutrition Chat (`ChatScreen` + `GeminiService.chat`)**: Maintains multi-turn conversation history injected with the user's `UserProfile` (caloric target, fitness goal, dietary preference) and optional active `NutritionInfo` context.
- **Reactive State & Local Persistence (`AppState`)**: Uses `ChangeNotifier` (`provider`) to coordinate onboarding routing, profile updates, notification settings, and scan history, persisting user preferences and profile JSON via `SharedPreferences`.
- **Material 3 Design System (`NutriTheme`)**: Custom light theme built on Material 3 color tokens, `Plus Jakarta Sans` / `Manrope` typography (`google_fonts`), and `flutter_animate` micro-interactions across a 4-tab `IndexedStack` shell (`Home`, `Chat`, `Scanner`, `Account`).
- **Secure Configuration**: API credentials are injected at compile/run time via `--dart-define=GEMINI_API_KEY=...` rather than hardcoded in source files.

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Framework** | Flutter (Dart SDK `>=3.0.0 <4.0.0`), Material 3 |
| **State Management** | `provider` (`ChangeNotifier`) |
| **AI / LLM Inference** | Google Gemini REST API (`v1beta/models/gemini-3.5-flash-lite:generateContent`) via `http` |
| **Local Persistence** | `shared_preferences` (JSON-serialized `UserProfile`, onboarding & notification flags) |
| **Media Capture** | `image_picker` (Camera & Photo Gallery) |
| **UI & Typography** | `google_fonts`, `flutter_animate`, `flutter_svg`, `cached_network_image`, `lottie` |
| **Utilities & Platform** | `intl`, `permission_handler`, `url_launcher`, Android Gradle Kotlin DSL (`com.pankajraikar.macrolens`) |

---

## API & Service Reference

MacroLens communicates directly with the Google Generative Language REST API over HTTPS (`https://generativelanguage.googleapis.com/v1beta`).

| Service Method | HTTP Method & Endpoint | Description | Auth / Key |
| :--- | :--- | :--- | :--- |
| `GeminiService.analyzeFoodImage` | `POST /models/gemini-3.5-flash-lite:generateContent` | Sends Base64 JPEG food/label image + user profile prompt; returns parsed `NutritionInfo`. | `?key=$GEMINI_API_KEY` (`--dart-define`) |
| `GeminiService.analyzeFoodText` | `POST /models/gemini-3.5-flash-lite:generateContent` | Sends natural-language meal description + user profile prompt; returns parsed `NutritionInfo`. | `?key=$GEMINI_API_KEY` (`--dart-define`) |
| `GeminiService.chat` | `POST /models/gemini-3.5-flash-lite:generateContent` | Multi-turn nutrition Q&A seeded with user goals and optional active food context. | `?key=$GEMINI_API_KEY` (`--dart-define`) |
| `AppState.init` / `updateUser` | Local (`SharedPreferences`) | Reads/writes `onboarded`, `notifications`, and `user_profile` JSON locally on device. | Device-local |

---

## Directory Structure

```text
MacroLens/
├── android/
│   └── app/
│       ├── build.gradle.kts                 # Android namespace & applicationId (com.pankajraikar.macrolens)
│       └── src/main/
│           ├── AndroidManifest.xml          # Camera, storage & internet permissions
│           └── kotlin/com/pankajraikar/macrolens/
│               └── MainActivity.kt          # FlutterActivity entry point
├── lib/
│   ├── main.dart                            # App bootstrap, orientation lock, Provider & router
│   ├── theme.dart                             # Material 3 color palette & typography tokens
│   ├── models/
│   │   └── models.dart                      # UserProfile, NutritionInfo, ChatMessage, RecentScan, DemoData
│   ├── services/
│   │   ├── app_state.dart                   # ChangeNotifier state & SharedPreferences persistence
│   │   └── gemini_service.dart              # Gemini multimodal, text & chat REST client
│   ├── screens/
│   │   ├── onboarding_screen.dart           # Multi-step onboarding & goal setup
│   │   ├── main_shell.dart                  # 4-tab IndexedStack navigation shell
│   │   ├── home_screen.dart                 # Daily calorie/macro dashboard & recent scans
│   │   ├── scanner_screen.dart              # Camera/gallery capture & AI analysis trigger
│   │   ├── nutrition_detail_screen.dart     # Detailed macro, vitamin, ingredient & insight view
│   │   ├── chat_screen.dart                 # Context-aware AI nutrition assistant
│   │   └── account_screen.dart              # Profile editor, goals & app preferences
│   └── widgets/
│       └── widgets.dart                     # Reusable UI cards, macro bars & app bar components
├── test/
│   └── widget_test.dart                     # Widget smoke test for MacroLensApp
├── .env.example                             # Environment variable template for GEMINI_API_KEY
├── analysis_options.yaml                    # Dart/Flutter lint configuration
└── pubspec.yaml                             # Package dependencies & asset manifest
```

---

## Setup & Execution

### Prerequisites
- Flutter SDK (`>=3.0.0 <4.0.0`)
- Android Studio / Xcode or a connected physical device / emulator
- A Google Gemini API key

### Installation & Run
1. **Clone the repository**
   ```bash
   git clone https://github.com/pankaj-raikar/macrolens.git
   cd macrolens
   ```
2. **Install dependencies**
   ```bash
   flutter pub get
   ```
3. **Configure your Gemini API key**
   Copy `.env.example` for reference, then pass your key via `--dart-define`:
   ```bash
   flutter run --dart-define=GEMINI_API_KEY=your_gemini_api_key_here
   ```
4. **Run static analysis & tests**
   ```bash
   flutter analyze
   flutter test
   ```

---

## Author

**Pankaj Raikar**
- GitHub: [https://github.com/pankaj-raikar](https://github.com/pankaj-raikar)
- Email: `pankajraikar6@gmail.com`
