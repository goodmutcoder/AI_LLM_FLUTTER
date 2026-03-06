# MVVM Refactor Note

This project was refactored to use the **MVVM (Model-View-ViewModel)** pattern.

## Structure
- **Model**: data classes in `lib/models/` and service classes in `lib/services/`
- **View**: UI screens in `lib/screens/`
- **ViewModel**: presentation/state logic in `lib/viewmodels/`

## Main changes
- Added `home_view_model.dart` to move the chapter list out of the home screen.
- Converted presentation state classes and notifiers into clearly named ViewModel files:
  - `chat_view_model.dart`
  - `ai_service_view_model.dart`
  - `ml_view_model.dart`
  - `mlkit_view_model.dart`
  - `rag_view_model.dart`
  - `image_gen_view_model.dart`
  - `detection_view_model.dart`
  - `theme_view_model.dart`
- Updated screens to read from ViewModels instead of directly using provider files.

## Short explanation
This Flutter AI demo was modified to follow the MVVM pattern. The Model layer contains the app data and service logic, the View layer contains the Flutter screens, and the ViewModel layer manages the UI state and presentation logic. The screens now observe ViewModels, which keeps the UI more separate from the logic and makes the code easier to organize.
