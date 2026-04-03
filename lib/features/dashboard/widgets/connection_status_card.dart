import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Widget displaying MQTT connection status.
class ConnectionStatusCard extends StatelessWidget {
  final bool isConnected;

  const ConnectionStatusCard({
    super.key,
    required this.isConnected,
  });

  @override
  Widget build(BuildContext context) {
    final color = isConnected ? AppColors.success : AppColors.error;
    final bgColor = isConnected
        ? AppColors.success.withOpacity(0.08)
        : AppColors.error.withOpacity(0.08);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.4), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            isConnected ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            isConnected ? 'MQTT Connected' : 'MQTT Disconnected',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
