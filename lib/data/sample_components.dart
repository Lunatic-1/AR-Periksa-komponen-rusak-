import '../models/component_model.dart';

/// Panduan SOP untuk tiga komponen yang didukung aplikasi.
/// Ini panduan umum, bukan data monitoring dan bukan status
/// komponen milik pengguna.
final List<Component> componentGuides = [
  Component(
    id: 'guide_fan',
    name: 'Fan / Kipas Pendingin',
    category: 'Pendingin (FAN)',
    description:
        'Kipas casing dan kipas CPU. Periksa bilah, debu, kabel yang '
        'menghalangi, dan putaran bearing.',
    issueDescription:
        'Tanda kerusakan yang umum: bilah patah, kipas macet, bunyi '
        'kasar, atau debu tebal yang menghambat aliran udara.',
    maintenanceSteps: [
      'Matikan PC dan cabut kabel daya sebelum membuka casing.',
      'Periksa apakah ada kabel atau kotoran yang menghalangi bilah kipas.',
      'Bersihkan debu dengan kuas lembut atau blower, tahan bilah agar tidak berputar bebas.',
      'Putar bilah perlahan dengan tangan; putaran harus halus tanpa bunyi kasar.',
      'Jika bilah patah atau motor macet, ganti unit kipas dengan ukuran dan konektor yang sama.',
    ],
  ),
  Component(
    id: 'guide_gpu',
    name: 'GPU / Kartu Grafis',
    category: 'Grafis (GPU)',
    description:
        'Kartu grafis diskret. Periksa kipas, heatsink, debu, dan '
        'kondisi fisik papan serta konektor daya.',
    issueDescription:
        'Tanda kerusakan yang umum: kipas GPU macet, heatsink penuh '
        'debu, komponen terbakar, atau konektor longgar.',
    maintenanceSteps: [
      'Matikan PC, cabut kabel daya, lalu lepaskan kabel daya tambahan GPU bila ada.',
      'Periksa kipas GPU dan bersihkan debu pada sirip heatsink.',
      'Pastikan GPU terpasang rapat di slot PCIe dan pengaitnya terkunci.',
      'Periksa tanda gosong, kapasitor kembung, atau jalur papan yang rusak.',
      'Jika ada tanda terbakar atau kipas mati, hentikan pemakaian dan bawa ke teknisi.',
    ],
  ),
  Component(
    id: 'guide_ram',
    name: 'RAM / Modul Memori',
    category: 'Memori (RAM)',
    description:
        'Modul memori DDR. Periksa pin konektor, pengait slot, dan '
        'kondisi fisik chip serta papan modul.',
    issueDescription:
        'Tanda kerusakan yang umum: pin konektor kotor atau teroksidasi, '
        'chip retak, atau modul tidak terpasang sampai terkunci.',
    maintenanceSteps: [
      'Matikan PC dan cabut kabel daya sebelum melepas RAM.',
      'Tekan pengait di kedua ujung slot, lalu angkat modul lurus ke atas.',
      'Bersihkan pin konektor perlahan dengan penghapus karet bersih.',
      'Bersihkan sisa kotoran dengan kuas antistatis.',
      'Pasang kembali sampai kedua pengait berbunyi klik, lalu uji nyala PC.',
    ],
  ),
];
