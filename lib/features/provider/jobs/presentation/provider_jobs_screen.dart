import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ProviderJobsScreen extends StatelessWidget {
  const ProviderJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Incoming requests will appear here.', style: TextStyle(color: AppColors.textSecondary)),
    );
  }
}