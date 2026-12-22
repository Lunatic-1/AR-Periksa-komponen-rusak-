// Versi DESKTOP (Windows) dari scanner_screen.dart.
// Bedanya dari versi integrasi HP:
//   1. Ada tombol "Pilih Foto" (file_selector) sebagai jalur utama.
//   2. Kamera dicoba, tapi kalau gagal/tidak ada, aplikasi TIDAK
//      crash (versi lama bisa crash di CameraPreview kalau
//      kamera kosong). Tombol kamera hanya muncul kalau siap.
// Model dan AiService tidak berubah.

import 'dart:io';

import 'package:ar_maintenance/screens/result_screen.dart';
import 'package:ar_maintenance/services/ai_service.dart';
import 'package:ar_maintenance/services/camera_service.dart';
import 'package:ar_maintenance/data/sample_components.dart';
import 'package:ar_maintenance/models/component_model.dart';
import 'package:ar_maintenance/widgets/scan_overlay.dart';
import 'package:camera/camera.dart';
import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;
  bool _isAnalyzing = false;
  bool _cameraReady = false;
  String? _cameraError;
  bool _isModelReady = false;
  String _modelStatus = 'Memuat model...';

  final AiService _aiService = AiService();
  final CameraService _cameraService = CameraService();

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      await _aiService.loadModel();
      if (!mounted) return;
      setState(() {
        _isModelReady = true;
        _modelStatus = 'Model siap';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _modelStatus = 'Model gagal dimuat: $e');
    }
  }

  Future<void> _initializeCamera() async {
    // Desktop: webcam bisa saja tidak ada / plugin kamera gagal.
    // Kegagalan kamera TIDAK boleh bikin aplikasi crash, karena
    // jalur utama di desktop adalah memilih file foto.
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() => _cameraError = 'Kamera tidak ditemukan');
        }
        return;
      }
      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      _initializeControllerFuture = _cameraController!.initialize();
      await _initializeControllerFuture;
      if (mounted) setState(() => _cameraReady = true);
    } catch (e) {
      if (mounted) {
        setState(() => _cameraError = 'Kamera tidak bisa dipakai: $e');
      }
    }
  }

  // Jalur utama desktop: pilih foto komponen dari file, lalu
  // klasifikasikan bytes-nya langsung (tanpa kamera).
  Future<void> _pickAndAnalyze() async {
    if (_isAnalyzing || !_isModelReady) return;
    const typeGroup = fs.XTypeGroup(
      label: 'Foto komponen',
      extensions: <String>['jpg', 'jpeg', 'png', 'bmp', 'webp'],
    );
    final fs.XFile? picked =
        await fs.openFile(acceptedTypeGroups: <fs.XTypeGroup>[typeGroup]);
    if (picked == null) return; // user batal memilih

    setState(() => _isAnalyzing = true);
    try {
      final bytes = await picked.readAsBytes();
      final result = _aiService.classifyBytes(bytes);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            component: _componentForResult(result),
            confidence: result.confidence,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Analisis foto gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  // Jalur HP: ambil foto pakai kamera bawaan (image_picker lewat
  // CameraService), lalu klasifikasikan. Di desktop jalur ini bisa
  // gagal dengan aman dan pengguna diarahkan ke tombol Pilih Foto.
  Future<void> _takePhotoAndAnalyze() async {
    if (_isAnalyzing || !_isModelReady) return;
    final result = await _cameraService.takePhoto();
    await _handlePhotoResult(result);
  }

  // Jalur HP: pilih foto dari galeri, lalu klasifikasikan.
  Future<void> _pickGalleryAndAnalyze() async {
    if (_isAnalyzing || !_isModelReady) return;
    final result = await _cameraService.pickFromGallery();
    await _handlePhotoResult(result);
  }

  Future<void> _handlePhotoResult(PhotoResult photo) async {
    if (!mounted) return;
    if (photo.file == null) {
      // Dibatalkan pengguna: diam saja, bukan error.
      if (photo.failure == null) return;
      final message = switch (photo.failure!) {
        PhotoFailure.permissionDenied =>
          'Izin kamera ditolak. Izinkan kamera, atau pakai tombol Pilih Foto.',
        PhotoFailure.permissionPermanentlyDenied =>
          'Izin kamera ditolak permanen. Buka Pengaturan aplikasi, atau pakai tombol Pilih Foto.',
        PhotoFailure.error =>
          'Kamera/galeri tidak bisa dipakai di perangkat ini. Pakai tombol Pilih Foto.',
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    setState(() => _isAnalyzing = true);
    try {
      final result = await _aiService.classify(photo.file!);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            component: _componentForResult(result),
            confidence: result.confidence,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Analisis foto gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _aiService.dispose();
    super.dispose();
  }

  // Label model (FAN/GPU/RAM) -> data komponen contoh di
  // lib/data/sample_components.dart, supaya ResultScreen yang sudah
  // ada bisa dipakai tanpa diubah.
  Component _componentForResult(DetectionResult result) {
    final Component base;
    switch (result.component) {
      case 'GPU':
        base = sampleComponents[1]; // GPU RTX 3060
        break;
      case 'RAM':
        base = sampleComponents[0]; // RAM DDR4
        break;
      case 'FAN':
      default:
        base = sampleComponents[3]; // Fan 120mm
    }
    // Status HARUS mengikuti prediksi model, bukan status contoh bawaan.
    // Tanpa ini GPU_normal tampil "rusak" dan FAN_damaged tampil "sehat".
    return Component(
      id: base.id,
      name: base.name,
      category: base.category,
      modelAssetPath: base.modelAssetPath,
      description: 'Hasil klasifikasi model: ${result.label}',
      healthStatus:
          result.isDamaged ? ComponentHealth.damaged : ComponentHealth.good,
      issueDescription: result.isDamaged
          ? 'Model mendeteksi indikasi kerusakan pada komponen ini. '
              'Periksa secara visual sebelum menyimpulkan kerusakan asli.'
          : 'Model tidak mendeteksi indikasi kerusakan pada foto ini.',
      maintenanceSteps: base.maintenanceSteps,
      temperature: base.temperature,
      usageHours: base.usageHours,
    );
  }

  Future<void> _analyzeFrame() async {
    if (_isAnalyzing || !_isModelReady) return;
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    setState(() => _isAnalyzing = true);

    try {
      // 1. Ambil SATU foto dari kamera (bukan frame video).
      //    Ini jauh lebih mudah dan stabil daripada menganalisis
      //    setiap frame secara real-time.
      final XFile photo = await controller.takePicture();

      // 2. Kirim foto ke model TFLite.
      final result = await _aiService.classify(File(photo.path));

      if (!mounted) return;

      // 3. Tampilkan hasil ASLI: label + confidence dari model.
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            component: _componentForResult(result),
            confidence: result.confidence,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scan gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Komponen'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          if (_cameraReady && _cameraController != null)
            Positioned.fill(child: CameraPreview(_cameraController!))
          else
            Positioned.fill(
              child: Container(
                color: const Color(0xFF0B111E),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.photo_library_outlined,
                            size: 64, color: Colors.white54),
                        const SizedBox(height: 16),
                        Text(
                          _cameraError ??
                              'Menyiapkan kamera... kalau lama, '
                                  'langsung pilih foto saja.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const ScanOverlay(),
          Positioned(
            left: 0,
            right: 0,
            bottom: 32,
            child: Column(
              children: [
                Text(
                  _modelStatus,
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isModelReady ? _pickAndAnalyze : null,
                      icon: const Icon(Icons.folder_open),
                      label: Text(
                        _isAnalyzing ? 'Menganalisis...' : 'Pilih Foto',
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isModelReady ? _takePhotoAndAnalyze : null,
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Ambil Foto'),
                    ),
                    ElevatedButton.icon(
                      onPressed:
                          _isModelReady ? _pickGalleryAndAnalyze : null,
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeri'),
                    ),
                    if (_cameraReady)
                      ElevatedButton.icon(
                        onPressed: _isModelReady ? _analyzeFrame : null,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Scan Kamera'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
