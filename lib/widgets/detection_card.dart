import 'package:flutter/material.dart';

import '../models/component_model.dart';

class DetectionCard extends StatelessWidget {
  final Component component;
  final VoidCallback? onTap;

  const DetectionCard({super.key, required this.component, this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (component.healthStatus) {
      ComponentHealth.good => const Color(0xFF1B6B3A),
      ComponentHealth.warning => const Color(0xFFB45309),
      ComponentHealth.damaged => const Color(0xFFA32A22),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: statusColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Icon(
              component.healthStatus == ComponentHealth.damaged
                  ? Icons.warning_rounded
                  : Icons.check_circle_rounded,
              color: statusColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    component.name,
                    style: const TextStyle(
                      color: Color(0xFF1C2128),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${component.category} - ${component.healthStatusText}',
                    style: const TextStyle(color: Color(0xFF5A6270)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8A919C)),
          ],
        ),
      ),
    );
  }
}
