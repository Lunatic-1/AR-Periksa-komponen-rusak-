import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/component_model.dart';
import 'component_detail_screen.dart';

class ResultScreen extends StatelessWidget {
  final Component component;
  final double confidence;

  /// Foto yang dikirim pengguna dan dianalisis model.
  /// Ditampilkan di bagian atas, penjelasan hasil ada di bawahnya.
  final Uint8List? photoBytes;

  const ResultScreen({
    super.key,
    required this.component,
    required this.confidence,
    this.photoBytes,
  });

  @override
  Widget build(BuildContext context) {
    final isDamaged = component.healthStatus == ComponentHealth.damaged;
    final statusColor = isDamaged
        ? const Color(0xFFE5534B)
        : (component.healthStatus == ComponentHealth.warning
              ? const Color(0xFFB45309)
              : const Color(0xFFB7E332));

    return Scaffold(
      backgroundColor: const Color(0xFF101211),
      appBar: AppBar(
        backgroundColor: const Color(0x161918FF),
        elevation: 0,
        title: const Text(
          'Hasil Diagnosa AI (MobileNetV2)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFFEEF0EA),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFFEEF0EA),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Foto yang dianalisis AI
                if (photoBytes != null) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF161918),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF262B26)),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Foto yang dianalisis',
                          style: TextStyle(
                            color: Color(0xFFA6ACA2),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            photoBytes!,
                            width: double.infinity,
                            height: 260,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                // Lingkaran tingkat keyakinan model
                Center(
                  child: SizedBox(
                    width: 132,
                    height: 132,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: confidence.clamp(0.0, 1.0),
                            strokeWidth: 10,
                            backgroundColor: const Color(0xFF1D221D),
                            valueColor: AlwaysStoppedAnimation(statusColor),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isDamaged
                                  ? Icons.warning_rounded
                                  : Icons.check_circle_rounded,
                              size: 30,
                              color: statusColor,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(confidence * 100).toStringAsFixed(1).replaceAll('.', ',')}%',
                              style: const TextStyle(
                                color: Color(0xFFEEF0EA),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Health Status title
                Text(
                  component.healthStatusText.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tingkat keyakinan model',
                  style: const TextStyle(
                    color: Color(0xFFA6ACA2),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),

                // Details Box
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0x161918FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF262B26)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            component.category,
                            style: const TextStyle(
                              color: Color(0xFFEEF0EA),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x161918FF),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'ID: ${component.id}',
                              style: const TextStyle(
                                color: Color(0xFFA6ACA2),
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        component.name,
                        style: const TextStyle(
                          color: Color(0xFFEEF0EA),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(height: 1, color: const Color(0xFF262B26)),
                      const SizedBox(height: 14),

                      const Text(
                        'Keterangan hasil:',
                        style: TextStyle(
                          color: Color(0xFFA6ACA2),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: isDamaged ? 'Rusak: ' : 'Normal: ',
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(text: component.issueDescription),
                          ],
                        ),
                        style: const TextStyle(
                          color: Color(0xFFEEF0EA),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ComponentDetailScreen(component: component),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEEF0EA),
                      foregroundColor: const Color(0xFF101211),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.build_rounded, size: 20),
                    label: const Text(
                      'Lihat Panduan Perbaikan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEEF0EA),
                      side: const BorderSide(color: Color(0xFFEEF0EA)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                    label: const Text(
                      'Periksa Komponen Lain',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
