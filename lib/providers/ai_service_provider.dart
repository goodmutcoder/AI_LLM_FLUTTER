import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AIService { gemini, openai }

class AIServiceState {
  final AIService selectedService;

  AIServiceState({this.selectedService = AIService.gemini});

  AIServiceState copyWith({AIService? selectedService}) {
    return AIServiceState(
      selectedService: selectedService ?? this.selectedService,
    );
  }
}

class AIServiceNotifier extends StateNotifier<AIServiceState> {
  AIServiceNotifier() : super(AIServiceState());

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

final aiServiceProvider = StateNotifierProvider<AIServiceNotifier, AIServiceState>((ref) {
  return AIServiceNotifier();
});
