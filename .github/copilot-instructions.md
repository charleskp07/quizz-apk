# Copilot Instructions for AI Agents

## Project Overview
- This is a Flutter mobile app for quizzes, organized by phases, themes, and questions.
- Main app logic is in `lib/`, with models, screens, and services separated by subfolder.
- The backend API is accessed via `ApiService` (`lib/services/api_service.dart`).

## Architecture & Data Flow
- **Models**: Domain objects are in `lib/models/` (e.g., `phase.dart`, `question.dart`, `theme.dart`).
- **Screens**: UI pages are in `lib/screens/`, including admin screens for managing questions, themes, and phases.
- **Services**: API communication is abstracted in `lib/services/api_service.dart`. All network calls should go through this service.
- **Assets**: Images and other static files are in `assets/`.
- **Platform Support**: Project includes Android, iOS, web, macOS, Linux, and Windows folders for platform-specific code.

## Developer Workflows
- **Build**: Run `flutter build <platform>` (e.g., `flutter build apk` for Android).
- **Run**: Use `flutter run` to launch the app on a device/emulator.
- **Test**: Run `flutter test` to execute unit/widget tests (see `test/widget_test.dart`).
- **Icons/Splash**: Managed via `flutter_launcher_icons.yaml` and `flutter_native_splash`.

## Project-Specific Patterns
- **State Management**: Uses `StatefulWidget` and local state. No external state management library detected.
- **API Usage**: Always use `ApiService` for HTTP requests. Do not call APIs directly from widgets.
- **Error Handling**: Show errors using `ScaffoldMessenger` snackbars (see `_showErrorSnackBar` in admin screens).
- **Admin Features**: Admin screens (e.g., `questions_admin_screen.dart`) use dialogs for CRUD operations.
- **Theme/Phase Logic**: Questions are linked to themes, which are linked to phases. Always fetch phases before themes/questions.

## Integration Points
- **External Dependencies**: Managed in `pubspec.yaml`. Use `flutter pub get` after changes.
- **Platform Channels**: No custom platform channel code detected.
- **Assets**: Reference images via `assets/images/` in code and declare in `pubspec.yaml`.

## Conventions
- **Naming**: Models use PascalCase (`Phase`, `THeme`, `Question`).
- **File Organization**: Keep models, screens, and services in their respective folders.
- **Localization**: No explicit localization detected, but structure supports adding it.

## Key Files
- `lib/main.dart`: App entry point.
- `lib/models/`: Data models.
- `lib/screens/`: UI screens (admin and user).
- `lib/services/api_service.dart`: API abstraction.
- `assets/images/`: Static assets.
- `pubspec.yaml`: Dependency and asset declarations.

---

**Example Pattern:**
- To add a question, use the dialog pattern in `questions_admin_screen.dart` and call `ApiService.createQuestion`.
- Always update UI state via `setState` after async operations.

---

For unclear or missing sections, please provide feedback to improve these instructions.