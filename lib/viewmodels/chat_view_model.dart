import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message.dart';
import '../services/gemini_service.dart';
import '../services/openai_service.dart';
import 'ai_service_view_model.dart';

class ChatViewState {
  final List<ChatMessage> messages;
  final bool isLoading;

  ChatViewState({required this.messages, this.isLoading = false});

  ChatViewState copyWith({List<ChatMessage>? messages, bool? isLoading}) {
    return ChatViewState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ChatViewModel extends StateNotifier<ChatViewState> {
  final GeminiService _geminiService = GeminiService();
  final OpenAIService _openAIService = OpenAIService();
  final Ref _ref;

  ChatViewModel(this._ref) : super(ChatViewState(messages: [])) {
    _addInitialMessage();
  }

  void _addInitialMessage() {
    final aiService = _ref.read(aiServiceViewModelProvider.notifier);
    final isConfigured = aiService.isGemini
        ? _geminiService.isConfigured
        : _openAIService.isConfigured;

    final serviceName = aiService.serviceName;
    final envKey = aiService.isGemini ? 'GEMINI_API_KEY' : 'OPENAI_API_KEY';

    state = state.copyWith(
      messages: [
        ChatMessage(
          role: 'assistant',
          content: isConfigured
              ? 'Hello! I am an AI Agent powered by $serviceName. I am ready to answer your questions.'
              : '$envKey not configured in .env file',
          timestamp: DateTime.now(),
        ),
      ],
    );
  }

  Future<void> addMessage(String content, String role) async {
    // Add user message
    state = state.copyWith(
      messages: [
        ...state.messages,
        ChatMessage(
          role: role,
          content: content,
          timestamp: DateTime.now(),
        ),
      ],
      isLoading: true,
    );

    if (role == 'user') {
      await _getAIResponse(content);
    }
  }

  Future<void> _getAIResponse(String userMessage) async {
    final aiService = _ref.read(aiServiceViewModelProvider.notifier);
    final isConfigured = aiService.isGemini
        ? _geminiService.isConfigured
        : _openAIService.isConfigured;
    final envKey = aiService.isGemini ? 'GEMINI_API_KEY' : 'OPENAI_API_KEY';

    if (!isConfigured) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(
            role: 'assistant',
            content: 'Cannot use service because $envKey is not configured in .env',
            timestamp: DateTime.now(),
          ),
        ],
        isLoading: false,
      );
      return;
    }

    try {
      final responseText = aiService.isGemini
          ? await _getGeminiResponse(userMessage)
          : await _getOpenAIResponse(userMessage);

      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(
            role: 'assistant',
            content: responseText,
            timestamp: DateTime.now(),
          ),
        ],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(
            role: 'assistant',
            content: 'Error: $e',
            timestamp: DateTime.now(),
          ),
        ],
        isLoading: false,
      );
    }
  }

  Future<String> _getGeminiResponse(String userMessage) async {
    final messagesForAPI = <Map<String, String>>[
      {
        'role': 'system',
        'content': 'You are an AI assistant that answers concisely, clearly, and politely',
      },
      ...state.messages
          .where((message) => message.content.trim().isNotEmpty)
          .map(
            (message) => {
              'role': message.role == 'assistant' ? 'assistant' : 'user',
              'content': message.content,
            },
          ),
    ];

    return await _geminiService.generateContent(messages: messagesForAPI);
  }

  Future<String> _getOpenAIResponse(String userMessage) async {
    final messagesForAPI = <Map<String, String>>[
      {
        'role': 'system',
        'content': 'You are an AI assistant that answers concisely, clearly, and politely',
      },
      ...state.messages
          .where((message) => message.content.trim().isNotEmpty)
          .map(
            (message) => {
              'role': message.role == 'assistant' ? 'assistant' : 'user',
              'content': message.content,
            },
          ),
    ];

    return await _openAIService.createChatCompletion(messages: messagesForAPI);
  }

  void clearChat() {
    state = ChatViewState(messages: []);
    _addInitialMessage();
  }

  void switchService(AIService newService) {
    _ref.read(aiServiceViewModelProvider.notifier).selectService(newService);
    clearChat();
  }
}

final chatViewModelProvider = StateNotifierProvider<ChatViewModel, ChatViewState>((ref) {
  return ChatViewModel(ref);
});
