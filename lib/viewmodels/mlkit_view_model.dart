import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'dart:math';

enum MLKitFeature { ocr, face, barcode }

class MLKitViewState {
  final Uint8List? imageBytes;
  final List<String> results;
  final bool isLoading;
  final String? error;
  final MLKitFeature? currentFeature;

  MLKitViewState({
    this.imageBytes,
    this.results = const [],
    this.isLoading = false,
    this.error,
    this.currentFeature,
  });

  MLKitViewState copyWith({
    Uint8List? imageBytes,
    List<String>? results,
    bool? isLoading,
    String? error,
    MLKitFeature? currentFeature,
  }) {
    return MLKitViewState(
      imageBytes: imageBytes ?? this.imageBytes,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentFeature: currentFeature ?? this.currentFeature,
    );
  }
}

class MLKitViewModel extends StateNotifier<MLKitViewState> {
  final ImagePicker _picker = ImagePicker();
  final Random _random = Random();

  // OCR Sample URLs from Unsplash - using different IDs for variety
  static const List<String> _ocrUnsplashUrls = [
    'https://images.unsplash.com/photo-1555680202-c86f0e12f086?w=800', // No Parking sign
    'https://images.unsplash.com/photo-1554224155-8d04cb21cd6c?w=800', // Document
    'https://images.unsplash.com/photo-1556742049-0cfed4f7a07d?w=800', // Receipt
    'https://images.unsplash.com/photo-1589998938112-cdfe4e7019c3?w=800', // Street sign
    'https://images.unsplash.com/photo-1565793298595-6a879b1d9492?w=800', // Menu sign
    'https://images.unsplash.com/photo-1450101499163-c8848c66ca85?w=800', // Store sign
  ];

  // Placehold.co URLs for OCR - generate dynamically
  static const List<String> _ocrPlaceholdTexts = [
    'Flutter+AI+Demo',
    'OCR+Test+123',
    'Hello+World',
    'Google+MLKit',
    'Text+Recognition',
    'Sample+Image',
  ];

  String _generatePlaceholdUrl() {
    final text = _ocrPlaceholdTexts[_random.nextInt(_ocrPlaceholdTexts.length)];
    final colors = [
      ['white', 'black'],
      ['black', 'white'],
      ['2563eb', 'white'], // blue
      ['dc2626', 'white'], // red
      ['16a34a', 'white'], // green
    ];
    final colorPair = colors[_random.nextInt(colors.length)];
    // IMPORTANT: .png must come after colors to get PNG format, not SVG
    return 'https://placehold.co/600x400/${colorPair[0]}/${colorPair[1]}.png?text=$text';
  }

  MLKitViewModel() : super(MLKitViewState());

  Future<void> pickFromGallery(MLKitFeature feature) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    state = state.copyWith(isLoading: true, error: null, currentFeature: feature);

    try {
      final imageBytes = await picked.readAsBytes();
      await _processImage(picked.path, feature, imageBytes);
    } catch (error) {
      state = MLKitViewState(
        isLoading: false,
        error: error.toString(),
        currentFeature: feature,
      );
    }
  }

  Future<void> _processImageFromBytes(Uint8List imageBytes, MLKitFeature feature) async {
    // For fromBytes, we need to provide metadata - create a generic input image
    // Try to use a file-based approach as fallback
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${tempDir.path}/sample_$timestamp.png');
    await file.writeAsBytes(imageBytes);

    await _processImage(file.path, feature, imageBytes);
  }

  Future<void> loadOCRSample(String type) async {
    state = state.copyWith(isLoading: true, error: null, currentFeature: MLKitFeature.ocr);

    try {
      String url;
      switch (type) {
        case 'unsplash':
          url = _ocrUnsplashUrls[_random.nextInt(_ocrUnsplashUrls.length)];
          break;
        case 'placehold':
          url = _generatePlaceholdUrl();
          break;
        case 'document':
          // Use specific document/signage images
          final docUrls = [
            'https://images.unsplash.com/photo-1554224155-8d04cb21cd6c', // Document
            'https://images.unsplash.com/photo-1589998938112-cdfe4e7019c3', // Street sign
            'https://images.unsplash.com/photo-1565793298595-6a879b1d9492', // Menu
          ];
          url = docUrls[_random.nextInt(docUrls.length)];
          break;
        default:
          url = _ocrUnsplashUrls.first;
      }

      await _loadAndProcessImage(url, MLKitFeature.ocr);
    } catch (error) {
      state = MLKitViewState(
        isLoading: false,
        error: error.toString(),
        currentFeature: MLKitFeature.ocr,
      );
    }
  }

  Future<void> loadFaceSample() async {
    state = state.copyWith(isLoading: true, error: null, currentFeature: MLKitFeature.face);

    try {
      // Fetch from RandomUser.me API
      final response = await http.get(Uri.parse('https://randomuser.me/api/?format=json'));
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch random user');
      }

      final jsonData = json.decode(response.body);
      final imageUrl = jsonData['results'][0]['picture']['large'] as String;

      await _loadAndProcessImage(imageUrl, MLKitFeature.face);
    } catch (error) {
      state = MLKitViewState(
        isLoading: false,
        error: error.toString(),
        currentFeature: MLKitFeature.face,
      );
    }
  }

  Future<void> loadBarcodeSample() async {
    state = state.copyWith(isLoading: true, error: null, currentFeature: MLKitFeature.barcode);

    try {
      // Generate QR code with random messages
      // Use larger size (500x500) and margin for better detection
      final messages = [
        'HelloFlutter',
        'GoogleMLKit',
        'FlutterAI',
        'SampleQR123',
        'TestBarcode',
        'MLKitDemo',
      ];
      final message = messages[_random.nextInt(messages.length)];
      // Increased size to 500x500 and added margin for better ML Kit detection
      final url = 'https://api.qrserver.com/v1/create-qr-code/?size=500x500&margin=20&data=$message';

      await _loadAndProcessImage(url, MLKitFeature.barcode);
    } catch (error) {
      state = MLKitViewState(
        isLoading: false,
        error: error.toString(),
        currentFeature: MLKitFeature.barcode,
      );
    }
  }

  Future<void> _loadAndProcessImage(String url, MLKitFeature feature) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        throw Exception('Failed to load image (status ${response.statusCode})');
      }

      final imageBytes = response.bodyBytes;

      // Validate we got some data
      if (imageBytes.isEmpty) {
        throw Exception('Downloaded image is empty');
      }

      await _processImageFromBytes(imageBytes, feature);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: error.toString(),
      );
    }
  }

  Future<void> _processImage(String path, MLKitFeature feature, Uint8List imageBytes) async {
    final inputImage = InputImage.fromFilePath(path);
    List<String> newResults = [];

    try {
      switch (feature) {
        case MLKitFeature.ocr:
          final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
          final recognizedText = await textRecognizer.processImage(inputImage);
          for (final block in recognizedText.blocks) {
            newResults.add(block.text);
          }
          await textRecognizer.close();
          if (newResults.isEmpty) {
            newResults.add('No text found');
          }
          break;

        case MLKitFeature.face:
          final options = FaceDetectorOptions(
            enableContours: true,
            enableClassification: true,
          );
          final faceDetector = FaceDetector(options: options);
          final faces = await faceDetector.processImage(inputImage);

          newResults.add('Faces found: ${faces.length}');
          for (int i = 0; i < faces.length; i++) {
            final face = faces[i];
            if (face.smilingProbability != null) {
              newResults.add(
                  'Face ${i + 1} smiling: ${(face.smilingProbability! * 100).toStringAsFixed(1)}%');
            }
            if (face.headEulerAngleY != null) {
              newResults.add(
                  'Turn left/right: ${face.headEulerAngleY!.toStringAsFixed(1)}°');
            }
          }
          await faceDetector.close();
          break;

        case MLKitFeature.barcode:
          final barcodeScanner = BarcodeScanner(
            formats: [
              BarcodeFormat.qrCode,
              BarcodeFormat.aztec,
              BarcodeFormat.codabar,
              BarcodeFormat.code128,
              BarcodeFormat.code39,
              BarcodeFormat.code93,
              BarcodeFormat.dataMatrix,
              BarcodeFormat.ean13,
              BarcodeFormat.ean8,
              BarcodeFormat.itf,
              BarcodeFormat.upca,
              BarcodeFormat.upce,
            ],
          );
          final barcodes = await barcodeScanner.processImage(inputImage);

          if (barcodes.isEmpty) {
            newResults.add('No barcode/QR code found');
            newResults.add('Try pressing "Sample" again');
          } else {
            for (final barcode in barcodes) {
              newResults.add('Type: ${barcode.type.name}\nData: ${barcode.rawValue ?? 'N/A'}');
            }
          }
          await barcodeScanner.close();
          break;
      }

      state = MLKitViewState(
        imageBytes: imageBytes,
        results: newResults,
        isLoading: false,
        currentFeature: feature,
      );
    } catch (error) {
      state = MLKitViewState(
        imageBytes: imageBytes,
        results: ['Error: $error'],
        isLoading: false,
        error: error.toString(),
        currentFeature: feature,
      );
    }
  }

  void reset() {
    state = MLKitViewState();
  }
}

final mlKitViewModelProvider = StateNotifierProvider<MLKitViewModel, MLKitViewState>((ref) {
  return MLKitViewModel();
});
