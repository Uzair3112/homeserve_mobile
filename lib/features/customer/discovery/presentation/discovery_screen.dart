import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/provider_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../auth/providers/auth_provider.dart';

enum SortOption { nearest, topRated, lowestFee }

class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  String? _selectedService;
  bool _isListView = true;
  SortOption _sort = SortOption.topRated;

  @override
  Widget build(BuildContext context) {
    final providers = ref.watch(mockProvidersListProvider);

    var filtered = providers.where((p) {
      if (_selectedService == null) return true;
      final services = (p['services'] as List<dynamic>).cast<String>();
      return services.contains(_selectedService);
    }).toList();

    filtered.sort((a, b) {
      switch (_sort) {
        case SortOption.nearest:
          return (a['serviceRadiusKm'] as num).compareTo(b['serviceRadiusKm'] as num);
        case SortOption.topRated:
          return (b['ratingAvg'] as num).compareTo(a['ratingAvg'] as num);
        case SortOption.lowestFee:
          final aMin = _minFee(a);
          final bMin = _minFee(b);
          return aMin.compareTo(bMin);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Providers'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.slidersHorizontal),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildServiceChips(),
          _buildToolbar(),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: LucideIcons.searchX,
                    title: 'No Providers Found',
                    description: 'Try selecting a different service.',
                  )
                : _isListView ? _buildListView(filtered) : _buildMapView(),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceChips() {
    final allServices = ['all', ...AppConstants.serviceCategories];
    return Container(
      height: 48,
      color: AppColors.bgSecondary,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg, vertical: AppConstants.spacingSm),
        children: allServices.map((service) {
          final selected = (service == 'all' && _selectedService == null) || service == _selectedService;
          return Padding(
            padding: const EdgeInsets.only(right: AppConstants.spacingSm),
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedService = service == 'all' ? null : service);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: selected ? AppColors.accent : AppColors.bgTertiary,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Text(
                  service == 'all' ? 'All' : AppConstants.serviceCategoryLabels[service] ?? service,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: selected ? AppColors.bgPrimary : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg, vertical: AppConstants.spacingSm),
      color: AppColors.bgSecondary,
      child: Row(
        children: [
          _buildSortDropdown(),
          const Spacer(),
          IconButton(
            icon: Icon(_isListView ? LucideIcons.map : LucideIcons.list, color: AppColors.accent, size: 20),
            onPressed: () => setState(() => _isListView = !_isListView),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildSortDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMd, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<SortOption>(
          value: _sort,
          dropdownColor: AppColors.bgTertiary,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          isDense: true,
          items: const [
            DropdownMenuItem(value: SortOption.nearest, child: Text('Nearest')),
            DropdownMenuItem(value: SortOption.topRated, child: Text('Top Rated')),
            DropdownMenuItem(value: SortOption.lowestFee, child: Text('Lowest Fee')),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _sort = v);
          },
        ),
      ),
    );
  }

  Widget _buildListView(List<Map<String, dynamic>> providers) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      itemCount: providers.length,
      itemBuilder: (context, index) {
        final p = providers[index];
        final services = (p['services'] as List<dynamic>).cast<String>();
        final primaryService = services.isNotEmpty ? services.first : '';
        return Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
          child: ProviderCard(
            name: p['displayName'],
            photoUrl: p['photoUrl'],
            rating: (p['ratingAvg'] as num).toDouble(),
            reviewCount: p['ratingCount'] as int,
            service: AppConstants.serviceCategoryLabels[primaryService] ?? primaryService,
            visitFee: _minFee(p).toDouble(),
            distance: (p['serviceRadiusKm'] as num).toDouble(),
            isOnline: p['isOnline'] as bool,
            verified: p['status'] == 'verified',
            onView: () => context.go('/customer/provider-profile/${p['id']}'),
            onBook: () => context.go('/customer/create-booking', extra: p),
          ),
        );
      },
    );
  }

  Widget _buildMapView() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(AppConstants.spacingLg),
        height: 300,
        decoration: BoxDecoration(
          color: AppColors.bgTertiary,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.map, size: 48, color: AppColors.textMuted),
              SizedBox(height: AppConstants.spacingSm),
              Text('Map View', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
              Text('Google Maps integration coming soon', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  num _minFee(Map<String, dynamic> provider) {
    final fees = provider['fees'] as Map<String, dynamic>?;
    if (fees == null || fees.isEmpty) return 0;
    return fees.values.map((e) => (e as num).toDouble()).reduce((a, b) => a < b ? a : b);
  }
}
