import 'package:flutter/material.dart';

import 'maintenance_screen.dart';
import 'scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B111E),
      body: IndexedStack(
        index: _currentIndex,
        children: [_buildHome(context), const MaintenanceScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0F172A),
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build_rounded),
            label: 'Panduan SOP',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ScannerScreen()),
          );
        },
        backgroundColor: const Color(0xFF00F2FE),
        foregroundColor: const Color(0xFF0B111E),
        icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
        label: const Text(
          'Pindai AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildHome(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
        children: [
          const Text(
            'AR Periksa Komponen Rusak',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Periksa kondisi FAN, GPU, dan RAM dari foto. Model '
            'MobileNetV2 berjalan langsung di perangkat dan '
            'menghasilkan label normal atau rusak beserta tingkat '
            'keyakinannya.',
            style: TextStyle(color: Color(0xFFCBD5E1), height: 1.45),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScannerScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.camera_alt_rounded),
              label: const Text(
                'Mulai Periksa Komponen',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Komponen yang didukung',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const _SupportedComponent(
            icon: Icons.air_rounded,
            title: 'FAN',
            subtitle: 'Kipas casing dan kipas CPU',
          ),
          const _SupportedComponent(
            icon: Icons.memory_rounded,
            title: 'GPU',
            subtitle: 'Kartu grafis diskret',
          ),
          const _SupportedComponent(
            icon: Icons.developer_board_rounded,
            title: 'RAM',
            subtitle: 'Modul memori DDR',
          ),
          const SizedBox(height: 28),
          const Text(
            'Cara memakai',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const _StepText(
            number: '1',
            text: 'Buka Pindai AI dan tunggu tulisan "Model siap".',
          ),
          const _StepText(
            number: '2',
            text:
                'Ambil foto komponen dari dekat dengan cahaya cukup, '
                'atau pilih foto yang sudah ada.',
          ),
          const _StepText(
            number: '3',
            text:
                'Baca label dan tingkat keyakinannya. Jika aplikasi '
                'meminta foto ulang, hasil belum cukup yakin untuk '
                'dijadikan kesimpulan.',
          ),
          const _StepText(
            number: '4',
            text:
                'Ikuti panduan tindakan pada halaman hasil dan '
                'periksa komponen secara visual sebelum memutuskan '
                'perbaikan atau penggantian.',
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF131D2E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: const Text(
              'Hasil aplikasi adalah indikasi awal dari foto, bukan '
              'vonis kerusakan. Kelas rusak pada data latih sebagian '
              'besar masih berasal dari data sintetis, jadi foto yang '
              'buram, gelap, atau terlalu jauh bisa menghasilkan '
              'prediksi yang meleset.',
              style: TextStyle(color: Color(0xFFCBD5E1), height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportedComponent extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SupportedComponent({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131D2E),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF38BDF8), size: 28),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(subtitle, style: const TextStyle(color: Color(0xFF94A3B8))),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepText extends StatelessWidget {
  final String number;
  final String text;

  const _StepText({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: const Color(0xFF0284C7),
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFFCBD5E1), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
