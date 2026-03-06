import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/openai_service.dart';

class RAGViewState {
  final String query;
  final String answer;
  final List<String> retrievedDocs;
  final bool isLoading;

  RAGViewState({
    required this.query,
    required this.answer,
    required this.retrievedDocs,
    required this.isLoading,
  });

  RAGViewState copyWith({
    String? query,
    String? answer,
    List<String>? retrievedDocs,
    bool? isLoading,
  }) {
    return RAGViewState(
      query: query ?? this.query,
      answer: answer ?? this.answer,
      retrievedDocs: retrievedDocs ?? this.retrievedDocs,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class RAGViewModel extends StateNotifier<RAGViewState> {
  RAGViewModel()
      : super(RAGViewState(
          query: '',
          answer: '',
          retrievedDocs: [],
          isLoading: false,
        ));

  final List<String> documents = [
    'Flutter is a framework from Google for building cross-platform apps with a single codebase',
    'Dart is the main programming language of Flutter and supports async/await',
    'Popular state management in Flutter includes Riverpod, Provider, BLoC',
    'Widgets in Flutter are divided into StatelessWidget and StatefulWidget',
    'BuildContext is used to access widget position in tree and inherited data',
    'Hot Reload allows you to see code changes instantly without restarting the app',
    'pubspec.yaml declares dependencies, assets and app metadata',
    'Navigator and GoRouter are used for routing and screen management in apps',
  ];

  final OpenAIService _openAIService = OpenAIService();

  List<String> _tokenize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9ก-๙\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
  }

  List<String> _retrieveDocs(String query, {int topK = 3}) {
    final queryTokens = _tokenize(query).toSet();
    if (queryTokens.isEmpty) return documents.take(topK).toList();

    final scored = documents.map((doc) {
      final docTokens = _tokenize(doc).toSet();
      final overlap = queryTokens.intersection(docTokens).length;
      final union = queryTokens.union(docTokens).length;
      final score = union == 0 ? 0.0 : overlap / union;
      return (doc, score);
    }).toList();

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    final retrieved = scored
        .where((entry) => entry.$2 > 0)
        .take(topK)
        .map((entry) => entry.$1)
        .toList();

    if (retrieved.isEmpty) {
      return documents.take(topK).toList();
    }
    return retrieved;
  }

  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true, query: query);
    final retrieved = _retrieveDocs(query);

    try {
      if (!_openAIService.isConfigured) {
        final fallbackAnswer =
            'Summary from retrieved docs: ${retrieved.join(' | ')}\n\nInitial answer: "$query" is related to the above topics';
        state = RAGViewState(
          query: query,
          answer: fallbackAnswer,
          retrievedDocs: retrieved,
          isLoading: false,
        );
        return;
      }

      final contextText = retrieved
          .asMap()
          .entries
          .map((entry) => '[Document ${entry.key + 1}] ${entry.value}')
          .join('\n');

      final prompt = '''
You are a Flutter teaching assistant
Answer questions based on the given context

Context:
$contextText

Question: $query

Requirements:
- Answer in English
- Be concise and easy to understand
- If context is insufficient, say information is insufficient and suggest what to search for
''';

      final answer = await _openAIService.createChatCompletion(
        messages: [
          {
            'role': 'system',
            'content':
                'You are a Flutter teaching assistant that answers only from the given context',
          },
          {
            'role': 'user',
            'content': prompt,
          },
        ],
        temperature: 0.3,
      );

      state = RAGViewState(
        query: query,
        answer: answer,
        retrievedDocs: retrieved,
        isLoading: false,
      );
    } catch (error) {
      state = RAGViewState(
        query: query,
        answer: 'Error while generating answer: $error',
        retrievedDocs: retrieved,
        isLoading: false,
      );
    }
  }

  void clearSearch() {
    state = RAGViewState(
      query: '',
      answer: '',
      retrievedDocs: [],
      isLoading: false,
    );
  }
}

final ragViewModelProvider = StateNotifierProvider<RAGViewModel, RAGViewState>((ref) {
  return RAGViewModel();
});

final ragDocumentsProvider = Provider<List<String>>((ref) {
  return ref.watch(ragViewModelProvider).retrievedDocs.isNotEmpty
      ? ref.watch(ragViewModelProvider).retrievedDocs
      : [];
});
