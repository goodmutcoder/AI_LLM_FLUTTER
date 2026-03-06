import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AIService { gemini, openai }

class AIServiceViewState {
  final AIService selectedService;

  AIServiceViewState({this.selectedService = AIService.gemini});

  AIServiceViewState copyWith({AIService? selectedService}) {
    return AIServiceViewState(
      selectedService: selectedService ?? this.selectedService,
    );
  }
}

class AIServiceViewModel extends StateNotifier<AIServiceViewState> {
  AIServiceViewModel() : super(AIServiceViewState());

  void selectService(AIService service) {
    state = state.copyWith(selectedService: service);
  }

  String get serviceName {
    switch (state.selectedService) {
      case AIService.gemini:
        return 'Google Gemini';
      case AIService.openai:
        return 'OpenAI (GPT-4)';
    }
  }

  bool get isGemini => state.selectedService == AIService.gemini;
  bool get isOpenAI => state.selectedService == AIService.openai;
}

final aiServiceViewModelProvider = StateNotifierProvider<AIServiceViewModel, AIServiceViewState>((ref) {
  return AIServiceViewModel();
});
