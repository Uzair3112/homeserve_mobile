import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/star_rating.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../services/firestore/data_providers.dart';

class ProviderProfileScreen extends ConsumerWidget {
  final String providerId;

  const ProviderProfileScreen({super.key, required this.providerId});

  static const _dayLabels = {
    'mon': 'Monday',
    'tue': 'Tuesday',
    'wed': 'Wednesday',
    'thu': 'Thursday',
    'fri': 'Friday',
    'sat': 'Saturday',
    'sun': 'Sunday',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerAsync = ref.watch(providerByIdMapProvider(providerId));

    return providerAsync.when(
      data: (provider) {
        if (provider == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Provider Profile')),
            body: const EmptyState(
              icon: LucideIcons.userX,
              title: 'Provider Not Found',
              description: 'This provider does not exist.',
            ),
          );
        }

        final services = (provider['services'] as List<dynamic>).cast<String>();
        final visitFee = (provider['visitFee'] as num?)?.toDouble() ?? 0;
        final workingHours = provider['workingHours'] as Map<String, dynamic>;
        final ratingAvg = (provider['ratingAvg'] as num).toDouble();
        final ratingCount = provider['ratingCount'] as int;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(LucideIcons.arrowLeft),
              onPressed: () => context.pop(),
            ),
            title: const Text('Provider Profile'),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.spacingLg, AppConstants.spacingLg, AppConstants.spacingLg, 100,
                  ),
                  children: [
                    _buildHeader(provider),
                    const SizedBox(height: AppConstants.spacingXl),
                    _buildRatingSummary(ratingAvg, ratingCount),
                    const SizedBox(height: AppConstants.spacingXl),
                    _buildAbout(provider['bio'] as String?),
                    const SizedBox(height: AppConstants.spacingXl),
                    _buildServicesFees(services, visitFee),
                    const SizedBox(height: AppConstants.spacingXl),
                    _buildWorkingHours(workingHours),
                    const SizedBox(height: AppConstants.spacingXl),
                    _buildServiceRadius(provider['serviceRadiusKm'] as int),
                  ],
                ),
              ),
              _buildBottomBar(context, provider, services),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Provider Profile')),
        body: Center(
          child: Text(
            'Failed to load provider: $e',
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> provider) {
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: AppColors.bgTertiary,
          backgroundImage: provider['photoUrl'] != null ? NetworkImage(provider['photoUrl'] as String) : null,
          child: provider['photoUrl'] == null
              ? const Icon(LucideIcons.user, size: 48, color: AppColors.textMuted)
              : null,
        ),
        const SizedBox(height: AppConstants.spacingMd),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              provider['displayName'] as String,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            if (provider['status'] == 'verified') ...[
              const SizedBox(width: 8),
              const Icon(LucideIcons.badgeCheck, size: 20, color: AppColors.accent),
            ],
          ],
        ),
        const SizedBox(height: AppConstants.spacingMd),
        Wrap(
          spacing: AppConstants.spacingSm,
          runSpacing: AppConstants.spacingSm,
          children: (provider['services'] as List<dynamic>).map<Widget>((s) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
              ),
              child: Text(
                AppConstants.serviceCategoryLabels[s] ?? s,
                style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w500),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRatingSummary(double rating, int count) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.accent),
          ),
          const SizedBox(width: AppConstants.spacingMd),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StarRating(rating: rating, size: 16),
              const SizedBox(height: 4),
              Text(
                '$count reviews',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAbout(String? bio) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('About'),
        const SizedBox(height: AppConstants.spacingMd),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            bio ?? 'No bio provided.',
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildServicesFees(List<String> services, double visitFee) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Services'),
        const SizedBox(height: AppConstants.spacingMd),
        Container(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppConstants.spacingSm,
                runSpacing: AppConstants.spacingSm,
                children: services.map((s) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      AppConstants.serviceCategoryLabels[s] ?? s,
                      style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w500),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              const Divider(color: AppColors.border),
              const SizedBox(height: AppConstants.spacingMd),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Visit Fee', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  Text(
                    visitFee > 0 ? 'Rs. ${visitFee.toStringAsFixed(0)}' : 'N/A',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkingHours(Map<String, dynamic> hours) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Working Hours'),
        const SizedBox(height: AppConstants.spacingMd),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: _dayLabels.entries.map((entry) {
              final dayData = hours[entry.key] as Map<String, dynamic>?;
              final isOff = dayData?['isOff'] == true;
              final time = isOff ? 'Off' : '${dayData?['open']} - ${dayData?['close']}';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg, vertical: AppConstants.spacingMd),
                decoration: BoxDecoration(
                  border: _dayLabels.entries.last.key == entry.key ? null : const Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.value, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 14,
                        color: isOff ? AppColors.error : AppColors.textSecondary,
                        fontWeight: isOff ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceRadius(int radiusKm) {
    return Row(
      children: [
        const Icon(LucideIcons.mapPin, size: 16, color: AppColors.textMuted),
        const SizedBox(width: AppConstants.spacingSm),
        Text(
          'Service Radius: $radiusKm km',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, Map<String, dynamic> provider, List<String> services) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppConstants.spacingLg, AppConstants.spacingMd, AppConstants.spacingLg, AppConstants.spacingXl),
      decoration: const BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: AppButton(
        label: 'Book Now',
        onPressed: () => context.push('/customer/create-booking', extra: provider),
        icon: LucideIcons.calendarCheck,
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    );
  }
}
