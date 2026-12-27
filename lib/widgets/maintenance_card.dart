import 'package:flutter/material.dart';

import '../models/component_model.dart';
import '../screens/component_detail_screen.dart';
import '../theme.dart';

/// Baris panduan SOP: ikon komponen, nama, keterangan singkat,
/// dan tanda panah. Mengetuk baris membuka detail panduan.
class MaintenanceCard extends StatelessWidget {
  final Component component;
  final VoidCallback? onSolveStep;

  const MaintenanceCard({super.key, required this.component, this.onSolveStep});

  IconData get _icon {
    final key = '${component.name} ${component.category}'.toUpperCase();
    if (key.contains('FAN')) return Icons.air_rounded;
    if (key.contains('GPU')) return Icons.memory_rounded;
    return Icons.developer_board_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF161918),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ComponentDetailScreen(component: component),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: kSoftBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_icon, color: kPrimary, size: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      component.name,
                      style: const TextStyle(
                        color: kText,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      component.issueDescription,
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
        ),
      ),
    );
  }
}
