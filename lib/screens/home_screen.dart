import 'package:flutter/material.dart';

import '../models/scan_history_entry.dart';
import '../services/history_service.dart';
import 'maintenance_screen.dart';
import 'scanner_screen.dart';

const _bg = Color(0xFF0B111E);
const _surface = Color(0xFF131D2E);
const _border = Color(0xFF22314D);
const _cyan = Color(0xFF38BDF8);
const _text = Color(0xFFF1F5F9);
const _muted = Color(0xFF94A3B8);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late Future<List<ScanHistoryEntry>> _history;

  @override
  void initState() {
    super.initState();
    _history = const HistoryService().load();
  }

  Future<void> _openScanner() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );
    if (!mounted) return;
    setState(() {
      _history = const HistoryService().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: IndexedStack(
        index: _currentIndex,
        children: [_buildHome(), const MaintenanceScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0F172A),
        indicatorColor: const Color(0xFF164E63),
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: _muted),
            selectedIcon: Icon(Icons.home_rounded, color: _cyan),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined, color: _muted),
            selectedIcon: Icon(Icons.build_rounded, color: _cyan),
            label: 'Panduan SOP',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScanner,
        backgroundColor: const Color(0xFF00C2E8),
        foregroundColor: const Color(0xFF06202B),
        icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
        label: const Text(
          'Pindai AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildHome() {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 104),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(),
                    const SizedBox(height: 24),
                    _hero(wide),
                    const SizedBox(height: 28),
                    const _SectionTitle(
                      title: 'Komponen yang didukung',
                      subtitle: 'Tiga komponen ini yang bisa dikenali model.',
                    ),
                    const SizedBox(height: 14),
                    _supported(wide),
                    const SizedBox(height: 28),
                    const _SectionTitle(
                      title: 'Cara memakai',
                      subtitle: 'Empat langkah, tanpa pengaturan rumit.',
                    ),
                    const SizedBox(height: 14),
                    _steps(wide),
                    const SizedBox(height: 28),
                    _historySection(),
                    const SizedBox(height: 24),
                    _note(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFF082F49),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
          ),
          child: const Icon(
            Icons.precision_manufacturing_rounded,
            color: _cyan,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AR Periksa Komponen Rusak',
                style: TextStyle(
                  color: _text,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Periksa FAN, GPU, dan RAM dari foto',
                style: TextStyle(color: _muted, fontSize: 14),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF082F49),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: _border),
          ),
          child: const Text(
            'MobileNetV2',
            style: TextStyle(
              color: _cyan,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _hero(bool wide) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Foto komponennya,\nbiar model yang menilai.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            height: 1.15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Ambil foto dari dekat dengan cahaya cukup. Aplikasi '
          'menampilkan komponen, status normal atau rusak, dan '
          'tingkat keyakinannya. Hasil di bawah 60% diminta foto '
          'ulang, bukan dipaksakan jadi kesimpulan.',
          style: TextStyle(color: Color(0xFFD6EAF8), height: 1.5),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: _openScanner,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF075985),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.camera_alt_rounded),
              label: const Text(
                'Mulai Periksa Komponen',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => _currentIndex = 1),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF7DD3FC)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.build_rounded),
              label: const Text(
                'Lihat Panduan SOP',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(wide ? 34 : 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0369A1), Color(0xFF0C2D4D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFF155E75)),
      ),
      child: wide
          ? Row(
              children: [
                Expanded(child: content),
                const SizedBox(width: 32),
                const Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 150,
                  color: Color(0xFF7DD3FC),
                ),
              ],
            )
          : content,
    );
  }

  Widget _supported(bool wide) {
    const cards = [
      _SupportedCard(
        icon: Icons.air_rounded,
        title: 'FAN',
        subtitle: 'Kipas casing dan kipas CPU',
        detail: 'Bilah patah, macet, debu tebal',
      ),
      _SupportedCard(
        icon: Icons.memory_rounded,
        title: 'GPU',
        subtitle: 'Kartu grafis diskret',
        detail: 'Kipas macet, heatsink kotor, tanda gosong',
      ),
      _SupportedCard(
        icon: Icons.developer_board_rounded,
        title: 'RAM',
        subtitle: 'Modul memori DDR',
        detail: 'Pin kotor, chip retak, pemasangan longgar',
      ),
    ];
    if (!wide) {
      return Column(
        children: [
          for (final card in cards) ...[card, const SizedBox(height: 12)],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          Expanded(child: cards[i]),
          if (i != cards.length - 1) const SizedBox(width: 14),
        ],
      ],
    );
  }

  Widget _steps(bool wide) {
    const steps = [
      _StepCard(
        number: '1',
        title: 'Buka Pindai AI',
        text: 'Tunggu sampai tulisan "Model siap" muncul.',
      ),
      _StepCard(
        number: '2',
        title: 'Foto dari dekat',
        text: 'Komponen mengisi sebagian besar foto, cahaya cukup.',
      ),
      _StepCard(
        number: '3',
        title: 'Baca hasilnya',
        text: 'Label, status, dan tingkat keyakinan ditampilkan jelas.',
      ),
      _StepCard(
        number: '4',
        title: 'Ikuti panduannya',
        text: 'Periksa visual dulu sebelum memperbaiki atau mengganti.',
      ),
    ];
    if (!wide) {
      return Column(
        children: [
          for (final step in steps) ...[step, const SizedBox(height: 12)],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(child: steps[i]),
          if (i != steps.length - 1) const SizedBox(width: 14),
        ],
      ],
    );
  }

  Widget _historySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: _SectionTitle(
                title: 'Riwayat scan terakhir',
                subtitle: 'Tersimpan di perangkat ini, maksimal 50 catatan.',
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                await const HistoryService().clear();
                if (!mounted) return;
                setState(() {
                  _history = const HistoryService().load();
                });
              },
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('Hapus'),
            ),
          ],
        ),
        const SizedBox(height: 14),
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
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _border),
                ),
                child: const Text(
                  'Belum ada riwayat. Hasil pemeriksaan pertamamu '
                  'akan muncul di sini.',
                  style: TextStyle(color: _muted, height: 1.45),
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

  Widget _note() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: _cyan),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Hasil aplikasi adalah indikasi awal dari foto, bukan '
              'vonis kerusakan. Kelas rusak pada data latih sebagian '
              'besar masih berasal dari data sintetis, jadi foto yang '
              'buram, gelap, atau terlalu jauh bisa meleset.',
              style: TextStyle(color: Color(0xFFCBD5E1), height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _text,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: _muted)),
      ],
    );
  }
}

class _SupportedCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String detail;

  const _SupportedCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF082F49),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: _cyan, size: 26),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: _text,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(color: Color(0xFFCBD5E1), height: 1.4),
          ),
          const SizedBox(height: 12),
          Text(
            detail,
            style: const TextStyle(color: _muted, fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String number;
  final String title;
  final String text;

  const _StepCard({
    required this.number,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF0284C7),
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(color: _text, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(text, style: const TextStyle(color: _muted, height: 1.45)),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final ScanHistoryEntry entry;

  const _HistoryRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = entry.isDamaged
        ? const Color(0xFFEF4444)
        : const Color(0xFF10B981);
    final time = entry.scannedAt;
    final stamp =
        '${time.day.toString().padLeft(2, '0')}/'
        '${time.month.toString().padLeft(2, '0')}/${time.year} '
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Icon(
            entry.isDamaged
                ? Icons.warning_rounded
                : Icons.check_circle_rounded,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entry.component} - '
                  '${entry.isDamaged ? 'Rusak' : 'Normal'}',
                  style: const TextStyle(
                    color: _text,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  stamp,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${(entry.confidence * 100).toStringAsFixed(1)}%',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
