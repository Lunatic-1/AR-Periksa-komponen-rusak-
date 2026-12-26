import 'package:flutter/material.dart';

import '../services/ar_service.dart';
import 'scanner_screen.dart';

/// Halaman informasi mode AR.
///
/// Visualisasi AR belum menjadi bagian dari aplikasi yang dipakai
/// sekarang: model 3D komponen belum tersedia. Halaman ini sengaja
/// tidak membuka kamera AR agar aplikasi tidak crash di perangkat
/// yang tidak mendukung ARCore.
class ARScanScreen extends StatelessWidget {
  const ARScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        title: const Text(
          'Mode AR',
          style: TextStyle(
            color: Color(0xFF1C2128),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF1C2128),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.view_in_ar_outlined,
                size: 64,
                color: Color(0xFF1F4E79),
              ),
              SizedBox(height: 16),
              Text(
                'Visualisasi AR belum tersedia',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF1C2128),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                const ArService().unavailableReason,
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF5A6270), height: 1.45),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ScannerScreen()),
                  );
                },
                child: const Text('Ke Pindai AI'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
