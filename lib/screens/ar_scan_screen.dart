import 'package:flutter/material.dart';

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
      backgroundColor: const Color(0xFF0B111E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text(
          'Mode AR',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.view_in_ar_outlined,
                size: 64,
                color: Color(0xFF38BDF8),
              ),
              SizedBox(height: 16),
              Text(
                'Visualisasi AR belum tersedia',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Fungsi yang sudah berjalan adalah pemeriksaan '
                'komponen dari foto dengan model MobileNetV2. '
                'Visualisasi AR akan ditambahkan setelah model 3D '
                'komponen siap.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFCBD5E1), height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
