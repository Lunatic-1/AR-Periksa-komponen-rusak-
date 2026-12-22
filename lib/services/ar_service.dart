/// Status fitur visualisasi AR.
///
/// Visualisasi AR belum diaktifkan karena model 3D komponen belum
/// tersedia. Layanan ini menjadi satu-satunya sumber status itu,
/// supaya layar AR tidak membuka kamera AR dan tidak crash di
/// perangkat yang tidak mendukung ARCore.
class ArService {
  const ArService();

  bool get isAvailable => false;

  String get unavailableReason =>
      'Visualisasi AR belum tersedia karena model 3D komponen '
      'belum dibuat. Fungsi yang sudah berjalan adalah pemeriksaan '
      'komponen dari foto dengan model MobileNetV2.';
}
