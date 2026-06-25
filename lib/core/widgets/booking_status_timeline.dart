import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../constants/app_constants.dart';

class StatusStep {
  final String label;
  final DateTime? timestamp;
  final bool isActive;
  final bool isCompleted;

  const StatusStep({
    required this.label,
    this.timestamp,
    this.isActive = false,
    this.isCompleted = false,
  });
}

class BookingStatusTimeline extends StatelessWidget {
  final List<StatusStep> steps;

  const BookingStatusTimeline({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          final stepIndex = index ~/ 2;
          final currentStep = steps[stepIndex];
          final nextStep = steps[stepIndex + 1];
          return _buildConnector(
            isActive: currentStep.isCompleted || (currentStep.isActive && nextStep.isActive),
          );
        }
        final stepIndex = index ~/ 2;
        return _buildStep(stepIndex);
      }),
    );
  }

  Widget _buildStep(int index) {
    final step = steps[index];
    final isLast = index == steps.length - 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: step.isCompleted
                    ? AppColors.success
                    : step.isActive
                        ? AppColors.accent
                        : AppColors.bgTertiary,
                border: Border.all(
                  color: step.isCompleted
                      ? AppColors.success
                      : step.isActive
                          ? AppColors.accent
                          : AppColors.border,
                  width: 2,
                ),
              ),
              child: step.isCompleted
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : step.isActive
                      ? Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.accent,
                          ),
                        )
                      : null,
            ),
            if (!isLast) const SizedBox(height: 4),
          ],
        ),
        const SizedBox(width: AppConstants.spacingMd),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: step.isActive || step.isCompleted
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: step.isCompleted
                        ? AppColors.success
                        : step.isActive
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                  ),
                ),
                if (step.timestamp != null)
                  Text(
                    _formatTimestamp(step.timestamp!),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnector({bool isActive = false}) {
    return Padding(
      padding: const EdgeInsets.only(left: 11),
      child: Container(
        width: 2,
        height: 24,
        color: isActive ? AppColors.accent : AppColors.border,
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
