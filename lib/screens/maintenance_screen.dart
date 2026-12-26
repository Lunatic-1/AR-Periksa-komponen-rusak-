import 'package:flutter/material.dart';

import '../data/component_guides.dart';
import '../widgets/maintenance_card.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final filtered = componentGuides.where((c) {
      return c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.issueDescription.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        title: const Text(
          'Panduan & SOP Perbaikan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1C2128),
          ),
        ),
      ),
      body: Column(
        children: [
          // Search & Filter header
          Container(
            color: const Color(0xFFF6F7F9),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                // Search field
                TextField(
                  style: const TextStyle(
                    color: Color(0xFF1C2128),
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari komponen atau masalah...',
                    hintStyle: const TextStyle(color: Color(0xFF8A919C)),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF1F4E79),
                      size: 20,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFD9DDE3)),
                    ),
                  ),
                  onChanged: (val) {
                    setState(() => _searchQuery = val);
                  },
                ),
              ],
            ),
          ),

          // List of maintenance cards
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 54,
                          color: const Color(0xFF8A919C),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada panduan yang cocok',
                          style: TextStyle(
                            color: const Color(0xFF5A6270),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      return MaintenanceCard(component: filtered[index]);
                    },
                  ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD9DDE3)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFA32A22),
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Sebelum memperbaiki\n',
                          style: TextStyle(
                            color: Color(0xFF1C2128),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: 'Matikan PC dan cabut kabel daya.',
                          style: TextStyle(color: Color(0xFF5A6270)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
