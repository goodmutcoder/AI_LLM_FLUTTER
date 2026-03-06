import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class MLLabel {
  final String text;
  final double confidence;

  const MLLabel({required this.text, required this.confidence});
}

class MLViewState {
  final String label;
  final double confidence;
  final bool isLoading;
  final List<MLLabel> labels;
  final String? imagePath;
  final Uint8List? imageBytes;
  final String? error;

  MLViewState({
    required this.label,
    required this.confidence,
    required this.isLoading,
    this.labels = const [],
    this.imagePath,
    this.imageBytes,
    this.error,
  });

  MLViewState copyWith({
    String? label,
    double? confidence,
    bool? isLoading,
    List<MLLabel>? labels,
    String? imagePath,
    Uint8List? imageBytes,
    String? error,
  }) {
    return MLViewState(
      label: label ?? this.label,
      confidence: confidence ?? this.confidence,
      isLoading: isLoading ?? this.isLoading,
      labels: labels ?? this.labels,
      imagePath: imagePath ?? this.imagePath,
      imageBytes: imageBytes ?? this.imageBytes,
      error: error,
    );
  }
}

class MLViewModel extends StateNotifier<MLViewState> {
  final ImagePicker _picker = ImagePicker();
  final ImageLabeler _imageLabeler =
      ImageLabeler(options: ImageLabelerOptions(confidenceThreshold: 0.5));

  MLViewModel() : super(MLViewState(label: '', confidence: 0.0, isLoading: false));

  Future<void> classifyFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final imageBytes = await picked.readAsBytes();
      final inputImage = InputImage.fromFilePath(picked.path);
      final labels = await _imageLabeler.processImage(inputImage);

      labels.sort((a, b) => b.confidence.compareTo(a.confidence));

      if (labels.isEmpty) {
        state = MLViewState(
          label: 'No clear objects found',
          confidence: 0,
          isLoading: false,
          labels: const [],
          imagePath: picked.path,
          imageBytes: imageBytes,
        );
        return;
      }

      final mappedLabels = labels
          .take(5)
          .map((label) =>
              MLLabel(text: label.label, confidence: label.confidence))
          .toList();

      state = MLViewState(
        label: mappedLabels.first.text,
        confidence: mappedLabels.first.confidence,
        isLoading: false,
        labels: mappedLabels,
        imagePath: picked.path,
        imageBytes: imageBytes,
      );
    } catch (error) {
      state = MLViewState(
        label: '',
        confidence: 0,
        isLoading: false,
        labels: const [],
        imagePath: picked.path,
        imageBytes: null,
        error: error.toString(),
      );
    }
  }

  Future<void> classifyDogFromAPI() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Fetch random dog image from Dog CEO API
      final response = await http
          .get(Uri.parse('https://dog.ceo/api/breeds/image/random'));

      if (response.statusCode != 200) {
        throw Exception('Failed to load dog image');
      }

      final data = json.decode(response.body);
      final imageUrl = data['message'] as String;

      // Download the image
      final imageResponse = await http.get(Uri.parse(imageUrl));
      if (imageResponse.statusCode != 200) {
        throw Exception('Failed to download image');
      }

      final imageBytes = imageResponse.bodyBytes;

      // Save to temp file for ML Kit
      final tempDir = await getTemporaryDirectory();
      final file = File(
          '${tempDir.path}/dog_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(imageBytes);

      // Classify the image
      final inputImage = InputImage.fromFilePath(file.path);
      final labels = await _imageLabeler.processImage(inputImage);

      labels.sort((a, b) => b.confidence.compareTo(a.confidence));

      if (labels.isEmpty) {
        state = MLViewState(
          label: 'No clear objects found',
          confidence: 0,
          isLoading: false,
          labels: const [],
          imagePath: file.path,
          imageBytes: imageBytes,
        );
        return;
      }

      final mappedLabels = labels
          .take(5)
          .map((label) =>
              MLLabel(text: label.label, confidence: label.confidence))
          .toList();

      state = MLViewState(
        label: mappedLabels.first.text,
        confidence: mappedLabels.first.confidence,
        isLoading: false,
        labels: mappedLabels,
        imagePath: file.path,
        imageBytes: imageBytes,
      );
    } catch (error) {
      state = MLViewState(
        label: '',
        confidence: 0,
        isLoading: false,
        labels: const [],
        error: error.toString(),
      );
    }
  }

  void reset() {
    state = MLViewState(
        label: '', confidence: 0.0, isLoading: false, labels: const []);
  }

  @override
  void dispose() {
    _imageLabeler.close();
    super.dispose();
  }
}

final mlViewModelProvider = StateNotifierProvider<MLViewModel, MLViewState>((ref) {
  return MLViewModel();
});
