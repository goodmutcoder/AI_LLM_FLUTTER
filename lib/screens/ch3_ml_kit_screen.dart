import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/mlkit_view_model.dart';

class MLKitScreen extends ConsumerStatefulWidget {
  const MLKitScreen({super.key});

  @override
  ConsumerState<MLKitScreen> createState() => _MLKitScreenState();
}

class _MLKitScreenState extends ConsumerState<MLKitScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      // Reset results when switching tabs
      ref.read(mlKitViewModelProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildImagePlaceholder(IconData icon, String text) {
    final mlkitResult = ref.watch(mlKitViewModelProvider);

    if (mlkitResult.imageBytes != null) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(mlkitResult.imageBytes!, fit: BoxFit.contain),
        ),
      );
    }

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSampleButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
    Color? color,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google ML Kit'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'OCR'),
            Tab(text: 'Face Detect'),
            Tab(text: 'Barcode'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOCRTab(context),
          _buildFaceDetectTab(context),
          _buildBarcodeTab(context),
        ],
      ),
    );
  }

  Widget _buildOCRTab(BuildContext context) {
    final mlkitResult = ref.watch(mlKitViewModelProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          _buildImagePlaceholder(Icons.image, 'Image display area'),
          const SizedBox(height: 24),

          // Gallery button
          ElevatedButton.icon(
            onPressed: mlkitResult.isLoading
                ? null
                : () => ref.read(mlKitViewModelProvider.notifier).pickFromGallery(MLKitFeature.ocr),
            icon: const Icon(Icons.photo_library),
            label: const Text('Select image from device'),
          ),
          const SizedBox(height: 24),

          // Sample section
          Text(
            'OCR samples:',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),

          // Sample buttons (full width each)
          _buildSampleButton(
            context,
            icon: Icons.image,
            label: 'Real photo from Unsplash',
            onPressed: mlkitResult.isLoading
                ? null
                : () => ref.read(mlKitViewModelProvider.notifier).loadOCRSample('unsplash'),
          ),
          const SizedBox(height: 8),
          _buildSampleButton(
            context,
            icon: Icons.text_fields,
            label: 'Generate text image (Placehold)',
            onPressed: mlkitResult.isLoading
                ? null
                : () => ref.read(mlKitViewModelProvider.notifier).loadOCRSample('placehold'),
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(height: 8),
          _buildSampleButton(
            context,
            icon: Icons.text_format,
            label: 'Document/Sign image',
            onPressed: mlkitResult.isLoading
                ? null
                : () => ref.read(mlKitViewModelProvider.notifier).loadOCRSample('document'),
            color: Theme.of(context).colorScheme.tertiary,
          ),
          const SizedBox(height: 32),

          if (mlkitResult.isLoading)
            Column(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
                const Text('Processing...'),
              ],
            )
          else if (mlkitResult.results.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Results:',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                ...mlkitResult.results.map((result) => _ResultCard(text: result)),
              ],
            )
          else if (mlkitResult.error != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Error: ${mlkitResult.error}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFaceDetectTab(BuildContext context) {
    final mlkitResult = ref.watch(mlKitViewModelProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          _buildImagePlaceholder(Icons.face, 'พื้นที่แสดงรูปภาพ'),
          const SizedBox(height: 24),

          // Row with gallery and sample buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: mlkitResult.isLoading
                      ? null
                      : () => ref.read(mlKitViewModelProvider.notifier).pickFromGallery(MLKitFeature.face),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Select image'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: mlkitResult.isLoading
                      ? null
                      : () => ref.read(mlKitViewModelProvider.notifier).loadFaceSample(),
                  icon: const Icon(Icons.person),
                  label: const Text('Sample'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          if (mlkitResult.isLoading)
            Column(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
                const Text('Detecting...'),
              ],
            )
          else if (mlkitResult.results.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Results:',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                ...mlkitResult.results.map((result) => _ResultCard(text: result)),
              ],
            )
          else if (mlkitResult.error != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Error: ${mlkitResult.error}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBarcodeTab(BuildContext context) {
    final mlkitResult = ref.watch(mlKitViewModelProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          _buildImagePlaceholder(Icons.qr_code_2, 'พื้นที่แสดงรูปภาพ'),
          const SizedBox(height: 24),

          // Row with gallery and sample buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: mlkitResult.isLoading
                      ? null
                      : () => ref.read(mlKitViewModelProvider.notifier).pickFromGallery(MLKitFeature.barcode),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Select image'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: mlkitResult.isLoading
                      ? null
                      : () => ref.read(mlKitViewModelProvider.notifier).loadBarcodeSample(),
                  icon: const Icon(Icons.qr_code),
                  label: const Text('Sample'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          if (mlkitResult.isLoading)
            Column(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
                const Text('Scanning...'),
              ],
            )
          else if (mlkitResult.results.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Results:',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                ...mlkitResult.results.map((result) => _ResultCard(text: result)),
              ],
            )
          else if (mlkitResult.error != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Error: ${mlkitResult.error}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String text;

  const _ResultCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
