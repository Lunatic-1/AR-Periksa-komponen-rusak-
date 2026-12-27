// Versi DESKTOP (Windows) dari scanner_screen.dart.
// Bedanya dari versi integrasi HP:
//   1. Ada tombol "Pilih Foto" (file_selector) sebagai jalur utama.
//   2. Kamera dicoba, tapi kalau gagal/tidak ada, aplikasi TIDAK
//      crash (versi lama bisa crash di CameraPreview kalau
//      kamera kosong). Tombol kamera hanya muncul kalau siap.
// Model dan AiService tidak berubah.

import 'dart:io';
import 'dart:typed_data';

import 'package:ar_maintenance/screens/result_screen.dart';
import 'package:ar_maintenance/services/ai_service.dart';
import 'package:ar_maintenance/services/camera_service.dart';
import 'package:ar_maintenance/models/scan_history_entry.dart';
import 'package:ar_maintenance/services/history_service.dart';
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
  // Kamera dipakai bersama antar kunjungan ke layar ini dan tidak
  // di-dispose saat layar ditutup. Plugin kamera Windows bisa
  // menutup aplikasi (crash native) bila controller dibuat dan
  // dibuang berulang kali, misalnya saat ganti komponen/layar.
  static CameraController? _sharedController;
  static Future<void>? _sharedInit;

  CameraController? get _cameraController => _sharedController;
  bool _isAnalyzing = false;
  bool _cameraReady = false;
  String? _cameraError;
  bool _isModelReady = false;
  bool _modelFailed = false;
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
    setState(() {
      _modelFailed = false;
      _modelStatus = 'Memuat model...';
    });
    try {
      await _aiService.loadModel();
      if (!mounted) return;
      setState(() {
        _isModelReady = true;
        _modelStatus = 'Model siap';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isModelReady = false;
        _modelFailed = true;
        _modelStatus = 'Model gagal dimuat: $e';
      });
    }
  }

  // Hasil selalu ditampilkan beserta tingkat keyakinannya,
  // tanpa gerbang ambang, agar alur presentasi lancar.

  Future<void> _showResult(
    DetectionResult result, {
    Uint8List? photoBytes,
  }) async {
    if (!mounted) return;
    if (_isAnalyzing) setState(() => _isAnalyzing = false);
    await const HistoryService().add(
      ScanHistoryEntry(
        label: result.label,
        confidence: result.confidence,
        scannedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          component: _componentForResult(result),
          confidence: result.confidence,
          photoBytes: photoBytes,
        ),
      ),
    );
  }

  Future<void> _initializeCamera() async {
    // Desktop: webcam bisa saja tidak ada / plugin kamera gagal.
    // Kegagalan kamera TIDAK boleh bikin aplikasi crash, karena
    // jalur utama di desktop adalah memilih file foto.
    try {
      if (_sharedController == null) {
        final cameras = await availableCameras();
        if (cameras.isEmpty) {
          if (mounted) {
            setState(
              () => _cameraError =
                  'Kamera tidak ditemukan / tidak bisa dipakai. '
                  'Gunakan Pilih Foto.',
            );
          }
          return;
        }
        _sharedController = CameraController(
          cameras.first,
          ResolutionPreset.high,
          enableAudio: false,
        );
        _sharedInit = _sharedController!.initialize();
      }
      await _sharedInit!.timeout(const Duration(seconds: 8));
      if (mounted) {
        setState(() {
          _cameraReady = _sharedController!.value.isInitialized;
          if (_cameraReady) _cameraError = null;
        });
      }
    } catch (e) {
      _sharedController = null;
      _sharedInit = null;
      if (mounted) {
        setState(
          () => _cameraError =
              'Kamera tidak ditemukan / tidak bisa dipakai. '
              'Gunakan Pilih Foto.',
        );
      }
    }
  }

  // Jalur utama desktop: pilih foto komponen dari file, lalu
  // klasifikasikan bytes-nya langsung (tanpa kamera).
  Future<void> _pickAndAnalyze() async {
    if (_isAnalyzing || !_isModelReady) return;
    const typeGroup = fs.XTypeGroup(
      label: 'Foto komponen',
      extensions: <String>['jpg', 'jpeg', 'png', 'bmp', 'webp', 'avif', 'gif'],
    );
    final fs.XFile? picked = await fs.openFile(
      acceptedTypeGroups: <fs.XTypeGroup>[typeGroup],
    );
    if (picked == null) return; // user batal memilih

    setState(() => _isAnalyzing = true);
    try {
      final bytes = await picked.readAsBytes();
      final result = await _aiService.classifyBytes(bytes);
      await _showResult(result, photoBytes: bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Analisis foto gagal. Coba lagi.')),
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
    // Kamera langsung (webcam Windows / kamera HP) didahulukan
    // supaya tidak hanya mengandalkan gambar lokal.
    if (_cameraReady) {
      await _analyzeFrame();
      return;
    }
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
          'Izin kamera ditolak. Izinkan kamera untuk mengambil foto.',
        PhotoFailure.permissionPermanentlyDenied =>
          'Aktifkan izin kamera lewat Pengaturan aplikasi.',
        PhotoFailure.error =>
          'Kamera tidak ditemukan / tidak bisa dipakai. Gunakan Pilih Foto.',
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    setState(() => _isAnalyzing = true);
    try {
      final bytes = await photo.file!.readAsBytes();
      final result = await _aiService.classify(photo.file!);
      await _showResult(result, photoBytes: bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Analisis foto gagal. Coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  void dispose() {
    // Kamera dan model sengaja tidak di-dispose di sini agar
    // kunjungan berikutnya memakai yang sama dan aplikasi tidak
    // tertutup sendiri karena crash native plugin.
    super.dispose();
  }

  // Hasil klasifikasi diubah menjadi data hasil yang sebenarnya:
  // nama komponen generik sesuai label, tanpa nama produk contoh,
  // suhu, atau jam pemakaian karangan.
  Component _componentForResult(DetectionResult result) {
    final (name, category, steps) = switch (result.component) {
      'GPU' => (
        'GPU / Kartu Grafis',
        'Grafis (GPU)',
        result.isDamaged
            ? const [
                'Hentikan pemakaian bila ada tanda gosong atau bau terbakar.',
                'Periksa kipas GPU dan bersihkan debu pada heatsink.',
                'Pastikan GPU terpasang rapat di slot PCIe dan kabel dayanya terkunci.',
                'Bawa ke teknisi bila kipas mati atau ada komponen papan yang rusak.',
              ]
            : const [
                'Bersihkan debu pada kipas dan heatsink secara berkala.',
                'Pastikan aliran udara casing tidak terhalang kabel.',
                'Pantau suhu GPU saat beban berat melalui perangkat lunak pemantau.',
              ],
      ),
      'RAM' => (
        'RAM / Modul Memori',
        'Memori (RAM)',
        result.isDamaged
            ? const [
                'Matikan PC dan cabut kabel daya sebelum melepas RAM.',
                'Bersihkan pin konektor perlahan dengan penghapus karet bersih.',
                'Pasang kembali sampai kedua pengait berbunyi klik.',
                'Uji dengan slot atau modul lain untuk memastikan sumber masalah.',
              ]
            : const [
                'Pastikan pengait slot RAM terkunci di kedua ujung.',
                'Bersihkan debu di sekitar slot secara berkala.',
                'Hindari menyentuh pin konektor dengan tangan langsung.',
              ],
      ),
      _ => (
        'Fan / Kipas Pendingin',
        'Pendingin (FAN)',
        result.isDamaged
            ? const [
                'Matikan PC dan cabut kabel daya sebelum memeriksa kipas.',
                'Periksa kabel atau kotoran yang menghalangi bilah kipas.',
                'Putar bilah perlahan; putaran harus halus tanpa bunyi kasar.',
                'Ganti unit kipas bila bilah patah atau motor macet.',
              ]
            : const [
                'Bersihkan debu pada bilah kipas secara berkala.',
                'Pastikan kabel tidak menyentuh bilah kipas.',
                'Periksa bunyi dan putaran kipas saat PC menyala.',
              ],
      ),
    };
    return Component(
      id: 'hasil_${result.label}',
      name: name,
      category: category,
      description: 'Hasil klasifikasi model: ${result.label}',
      healthStatus: result.isDamaged
          ? ComponentHealth.damaged
          : ComponentHealth.good,
      issueDescription: result.isDamaged
          ? 'Model mendeteksi indikasi kerusakan pada komponen ini. '
                'Periksa secara visual sebelum menyimpulkan kerusakan asli.'
          : 'Model tidak mendeteksi indikasi kerusakan pada foto ini.',
      maintenanceSteps: steps,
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
      final bytes = await photo.readAsBytes();
      final result = await _aiService.classify(File(photo.path));

      // 3. Tampilkan foto beserta hasil ASLI: label + confidence.
      await _showResult(result, photoBytes: bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Analisis foto gagal. Coba lagi.')),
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
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          if (_cameraReady && _cameraController != null)
            Positioned.fill(child: CameraPreview(_cameraController!))
          else
            Positioned.fill(
              child: Container(
                color: const Color(0xFF101211),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.photo_library_outlined,
                          size: 64,
                          color: Color(0xFFEEF0EA),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _cameraError ??
                              'Menyiapkan kamera... kalau lama, '
                                  'langsung pilih foto saja.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFA6ACA2)),
                        ),
                        if (_cameraError != null) ...[
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _cameraError = null;
                                _cameraReady = false;
                              });
                              _sharedController = null;
                              _sharedInit = null;
                              _initializeCamera();
                            },
                            icon: const Icon(Icons.videocam_outlined),
                            label: const Text('Coba Kamera Lagi'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const ScanOverlay(),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xF2161918),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF262B26)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 10,
                            color: _modelFailed
                                ? const Color(0xFFE5534B)
                                : _isModelReady
                                ? const Color(0xFFB7E332)
                                : const Color(0xFFB45309),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _modelStatus,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFEEF0EA),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tips foto: dekatkan kamera, cukup cahaya, '
                        'satu komponen per foto.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFA6ACA2),
                          fontSize: 13,
                        ),
                      ),
                      if (_modelFailed) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _loadModel,
                            child: const Text('Coba Muat Model Lagi'),
                          ),
                        ),
                      ],
                      if (_isAnalyzing) ...[
                        const SizedBox(height: 12),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Menganalisis...',
                              style: TextStyle(color: Color(0xFFEEF0EA)),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _isModelReady ? _pickAndAnalyze : null,
                            icon: const Icon(Icons.folder_open),
                            label: Text(
                              _isAnalyzing ? 'Menganalisis...' : 'Pilih Foto',
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _isModelReady
                                ? _takePhotoAndAnalyze
                                : null,
                            icon: const Icon(Icons.photo_camera),
                            label: const Text('Ambil Foto'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _isModelReady
                                ? _pickGalleryAndAnalyze
                                : null,
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Galeri'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Format: jpg, jpeg, png, bmp, webp, avif, gif',
                        style: TextStyle(
                          color: Color(0xFFA6ACA2),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
