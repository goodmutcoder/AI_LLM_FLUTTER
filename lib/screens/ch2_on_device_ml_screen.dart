import 'package:flutter/foundation.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/ml_view_model.dart';

class OnDeviceMLScreen extends ConsumerWidget {
  const OnDeviceMLScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mlResult = ref.watch(mlViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('On-device ML'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              'Select image from device for Image Labeling',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: mlResult.isLoading
                        ? null
                        : () =>
                            ref.read(mlViewModelProvider.notifier).classifyFromGallery(),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Select image'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: mlResult.isLoading
                        ? null
                        : () =>
                            ref.read(mlViewModelProvider.notifier).classifyDogFromAPI(),
                    icon: const Icon(Icons.pets),
                    label: const Text('Dog sample'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
            if (mlResult.imageBytes != null) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  mlResult.imageBytes!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 220,
                      width: double.infinity,
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child:
                          const Center(child: Text('Cannot display image')),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 40),
            if (mlResult.isLoading)
              Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    'Analyzing image...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              )
            else if (mlResult.error != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Error: ${mlResult.error}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else if (mlResult.label.isNotEmpty)
              Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            'Classification result',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            mlResult.label,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 200,
                            child: BarChart(
                              BarChartData(
                                borderData: FlBorderData(show: false),
                                barTouchData: BarTouchData(enabled: false),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        const titles = ['Confidence'];
                                        return Text(titles[value.toInt()]);
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          '${(value * 100).toStringAsFixed(0)}%',
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                barGroups: [
                                  BarChartGroupData(
                                    x: 0,
                                    barRods: [
                                      BarChartRodData(
                                        toY: mlResult.confidence,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        width: 60,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Accuracy:'),
                                Text(
                                  '${(mlResult.confidence * 100).toStringAsFixed(1)}%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(mlViewModelProvider.notifier).reset();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Test again'),
                  ),
                  if (mlResult.labels.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Top Labels',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...mlResult.labels.map(
                      (label) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.label_outline),
                        title: Text(label.text),
                        trailing: Text(
                            '${(label.confidence * 100).toStringAsFixed(1)}%'),
                      ),
                    ),
                  ],
                ],
              )
            else
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  kIsWeb
                      ? 'Select image to start classification with On-device ML'
                      : 'Select image above to start classification',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
