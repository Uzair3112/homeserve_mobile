import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/star_rating.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../customer/ratings/domain/rating.dart';

class ProviderReviewsScreen extends ConsumerWidget {
  const ProviderReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final userId = user?.id ?? '';
    final providerAsync = ref.watch(providerByIdMapProvider(userId));
    final ratingsAsync = ref.watch(providerRatingsProvider(userId));

    final providerData = providerAsync.valueOrNull;

    return ratingsAsync.when(
      data: (myRatings) {
        final sorted = List<Rating>.from(myRatings)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final ratingAvg = (providerData?['ratingAvg'] as num?)?.toDouble() ?? 0;
        final ratingCount = providerData?['ratingCount'] as int? ?? 0;

        final breakdown = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
        for (final r in sorted) {
          if (breakdown.containsKey(r.stars)) breakdown[r.stars] = breakdown[r.stars]! + 1;
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Reviews & Ratings')),
          body: sorted.isEmpty
              ? const EmptyState(
                  icon: LucideIcons.star,
                  title: 'No Reviews Yet',
                  description: 'Reviews from customers will appear here.',
                )
              : ListView(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacingXl),
                      decoration: BoxDecoration(
                        color: AppColors.bgSecondary,
                        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Column(
                            children: [
                              Text(
                                ratingAvg.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accent,
                                ),
                              ),
                              StarRating(rating: ratingAvg, size: 16),
                              const SizedBox(height: AppConstants.spacingXs),
                              Text(
                                '$ratingCount reviews',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(width: AppConstants.spacingXl),
                          Expanded(
                            child: Column(
                              children: [5, 4, 3, 2, 1].map((star) {
                                final count = breakdown[star] ?? 0;
                                final maxCount = breakdown.values.reduce((a, b) => a > b ? a : b);
                                final fraction = maxCount > 0 ? count / maxCount : 0.0;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 30,
                                        child: Text(
                                          '$star ★',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                      ),
                                      const SizedBox(width: AppConstants.spacingSm),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                                          child: LinearProgressIndicator(
                                            value: fraction,
                                            backgroundColor: AppColors.bgTertiary,
                                            valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                                            minHeight: 6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppConstants.spacingSm),
                                      SizedBox(
                                        width: 20,
                                        child: Text(
                                          '$count',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingXl),
                    ...sorted.map((rating) => Container(
                      margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                      padding: const EdgeInsets.all(AppConstants.spacingLg),
                      decoration: BoxDecoration(
                        color: AppColors.bgSecondary,
                        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.bgTertiary,
                                child: const Icon(LucideIcons.user, size: 16, color: AppColors.textMuted),
                              ),
                              const SizedBox(width: AppConstants.spacingSm),
                              Expanded(
                                child: Text(
                                  rating.customerName,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                ),
                              ),
                              Text(
                                _formatDate(rating.createdAt),
                                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          StarRating(rating: rating.stars.toDouble(), size: 14),
                          if (rating.review != null && rating.review!.isNotEmpty) ...[
                            const SizedBox(height: AppConstants.spacingSm),
                            Text(
                              rating.review!,
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                            ),
                          ],
                        ],
                      ),
                    )),
                    const SizedBox(height: AppConstants.spacingXxl),
                  ],
                ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Reviews & Ratings')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Reviews & Ratings')),
        body: Center(child: Text('Failed to load reviews: $e')),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
