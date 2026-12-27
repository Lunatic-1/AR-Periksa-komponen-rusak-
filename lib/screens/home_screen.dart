import 'package:flutter/material.dart';

import '../models/scan_history_entry.dart';
import '../services/history_service.dart';
import '../theme.dart';
import 'maintenance_screen.dart';
import 'scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _scannerVisited = false;
  late Future<List<ScanHistoryEntry>> _history;

  @override
  void initState() {
    super.initState();
    _history = const HistoryService().load();
  }

  // Pindai AI adalah tab, bukan halaman push. Dengan begitu
  // pratinjau kamera tidak dibongkar saat berpindah ke Beranda
  // atau Panduan SOP, yang sebelumnya membuat aplikasi tertutup
  // sendiri (force close) setelah selesai menganalisis.
  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
      if (index == 1) _scannerVisited = true;
      if (index == 0) _history = const HistoryService().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHome(),
          if (_scannerVisited)
            const ScannerScreen()
          else
            const SizedBox.shrink(),
          const MaintenanceScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: kMuted),
            selectedIcon: Icon(Icons.home_rounded, color: kPrimary),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_rounded, color: kMuted),
            selectedIcon: Icon(Icons.qr_code_scanner_rounded, color: kPrimary),
            label: 'Pindai AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined, color: kMuted),
            selectedIcon: Icon(Icons.build_rounded, color: kPrimary),
            label: 'Panduan SOP',
          ),
        ],
      ),
    );
  }

  Widget _buildHome() {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(title: const Text('AR Periksa Komponen Rusak')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _hero(),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => _selectTab(2),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFF161918),
                  ),
                  child: const Text('Lihat Panduan SOP'),
                ),
                const SizedBox(height: 18),
                const _SectionTitle('Komponen yang didukung'),
                const SizedBox(height: 10),
                const _SupportedRow(
                  icon: Icons.air_rounded,
                  title: 'FAN',
                  detail:
                      'Kipas casing dan CPU: bilah patah, macet, debu tebal',
                ),
                const SizedBox(height: 10),
                const _SupportedRow(
                  icon: Icons.memory_rounded,
                  title: 'GPU',
                  detail: 'Kartu grafis: kipas macet, heatsink kotor, gosong',
                ),
                const SizedBox(height: 10),
                const _SupportedRow(
                  icon: Icons.developer_board_rounded,
                  title: 'RAM',
                  detail: 'Modul DDR: pin kotor, chip retak, longgar',
                ),
                const SizedBox(height: 18),
                const _SectionTitle('Cara memakai'),
                const SizedBox(height: 10),
                _steps(),
                const SizedBox(height: 18),
                _historySection(),
                const SizedBox(height: 14),
                const Text(
                  'Hasil adalah indikasi awal dari foto, bukan vonis '
                  'kerusakan. Data kelas rusak sebagian besar sintetis.',
                  style: TextStyle(color: kMuted, fontSize: 13, height: 1.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161918),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Icon(Icons.air_rounded, size: 56, color: Color(0xFFB7E332)),
              Icon(Icons.memory_rounded, size: 72, color: Color(0xFFB7E332)),
              Icon(
                Icons.developer_board_rounded,
                size: 56,
                color: Color(0xFFB7E332),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Cek komponen PC dari satu foto',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'MobileNetV2 · hasil tampil beserta tingkat keyakinan',
            style: TextStyle(color: Color(0xFFB7E332), fontSize: 13),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _selectTab(1),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB7E332),
              foregroundColor: const Color(0xFFEEF0EA),
            ),
            child: const Text('Mulai Periksa Komponen'),
          ),
        ],
      ),
    );
  }

  Widget _steps() {
    const steps = [
      'Buka Pindai AI',
      'Foto dari dekat',
      'Baca hasilnya',
      'Ikuti panduannya',
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF161918),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: kPrimary,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: Color(0xFF101211),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    steps[i],
                    style: const TextStyle(color: kText, fontSize: 14),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _historySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle('Riwayat scan terakhir'),
                  SizedBox(height: 2),
                  Text(
                    'Tersimpan di perangkat ini, maksimal 50 catatan.',
                    style: TextStyle(color: kMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () async {
                await const HistoryService().clear();
                if (!mounted) return;
                setState(() {
                  _history = const HistoryService().load();
                });
              },
              child: const Text('Hapus'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<ScanHistoryEntry>>(
          future: _history,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(18),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final entries = snapshot.data ?? const <ScanHistoryEntry>[];
            if (entries.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF161918),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: kBorder),
                ),
                child: const Text(
                  'Belum ada riwayat. Hasil pemeriksaan pertamamu '
                  'akan muncul di sini.',
                  style: TextStyle(color: kMuted, height: 1.45),
                ),
              );
            }
            return Column(
              children: [
                for (final entry in entries.take(5)) ...[
                  _HistoryRow(entry: entry),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: kText,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _SupportedRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _SupportedRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF161918),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: kSoftBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: kPrimary, size: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: kText,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  detail,
                  style: const TextStyle(
                    color: kMuted,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: kMuted, size: 22),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final ScanHistoryEntry entry;

  const _HistoryRow({required this.entry});

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  IconData get _icon {
    switch (entry.component.toUpperCase()) {
      case 'FAN':
        return Icons.air_rounded;
      case 'GPU':
        return Icons.memory_rounded;
      default:
        return Icons.developer_board_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = entry.isDamaged ? kDanger : kSuccess;
    final time = entry.scannedAt;
    final stamp =
        '${time.day} ${_months[time.month - 1]}, '
        '${time.hour.toString().padLeft(2, '0')}.'
        '${time.minute.toString().padLeft(2, '0')}';
    final percent = (entry.confidence * 100)
        .toStringAsFixed(1)
        .replaceAll('.', ',');
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF161918),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kSoftBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_icon, color: kPrimary, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${entry.component} · ',
                        style: const TextStyle(
                          color: kText,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: entry.isDamaged ? 'Rusak' : 'Normal',
                        style: TextStyle(
                          color: color,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '$percent% · $stamp',
                  style: const TextStyle(color: kMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
