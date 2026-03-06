import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chapter.dart';
import '../screens/ch1_ai_agent_screen.dart';
import '../screens/ch2_on_device_ml_screen.dart';
import '../screens/ch3_ml_kit_screen.dart';
import '../screens/ch4_ai_ui_ux_screen.dart';
import '../screens/ch5_rag_screen.dart';
import '../screens/ch6_image_gen_screen.dart';
import '../screens/ch7_speech_screen.dart';
import '../screens/ch8_camera_ar_screen.dart';

class HomeViewState {
  final List<Chapter> chapters;
  const HomeViewState({required this.chapters});
}

class HomeViewModel extends Notifier<HomeViewState> {
  @override
  HomeViewState build() {
    return HomeViewState(
      chapters: const [
        Chapter(
            number: '1',
            title: 'AI Agent (LLM Chat)',
            subtitle: 'Chat with AI assistant',
            icon: Icons.smart_toy,
            tags: ['LLM', 'Chat', 'Conversation'],
            screenBuilder: AIAgentScreen.new),
        Chapter(
            number: '2',
            title: 'On-device ML',
            subtitle: 'On-device learning',
            icon: Icons.phone_android,
            tags: ['Classification', 'Model', 'Inference'],
            screenBuilder: OnDeviceMLScreen.new),
        Chapter(
            number: '3',
            title: 'Google ML Kit',
            subtitle: 'Google ML tools',
            icon: Icons.visibility,
            tags: ['Vision', 'Text', 'Barcode'],
            screenBuilder: MLKitScreen.new),
        Chapter(
            number: '4',
            title: 'AI-powered UI/UX',
            subtitle: 'Create UI with AI',
            icon: Icons.palette,
            tags: ['Generative', 'UI', 'Design'],
            screenBuilder: AIUIUXScreen.new),
        Chapter(
            number: '5',
            title: 'RAG for Flutter',
            subtitle: 'Answer questions from documents',
            icon: Icons.library_books,
            tags: ['RAG', 'Q&A', 'Knowledge'],
            screenBuilder: RAGScreen.new),
        Chapter(
            number: '6',
            title: 'AI Image Generation',
            subtitle: 'Generate images with AI',
            icon: Icons.image,
            tags: ['Text-to-Image', 'Generation'],
            screenBuilder: ImageGenScreen.new),
        Chapter(
            number: '7',
            title: 'Speech & Voice AI',
            subtitle: 'Voice and Text-to-Speech',
            icon: Icons.mic,
            tags: ['STT', 'TTS', 'Voice'],
            screenBuilder: SpeechScreen.new),
        Chapter(
            number: '8',
            title: 'AI Camera & AR',
            subtitle: 'Detect objects and AR',
            icon: Icons.camera_alt,
            tags: ['Detection', 'AR', 'Camera'],
            screenBuilder: CameraARScreen.new),
      ],
    );
  }
}

final homeViewModelProvider =
    NotifierProvider<HomeViewModel, HomeViewState>(HomeViewModel.new);
