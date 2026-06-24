import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ProviderDashboardScreen extends StatelessWidget {
  const ProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Performance Summary', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard('Completed Jobs', '0', AppColors.success),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard('Avg Rating', '5.0 ★', AppColors.warning),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String status, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.side(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 8),
          Text(status, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: accentColor)),
        ],
      ),
    );
  }
}