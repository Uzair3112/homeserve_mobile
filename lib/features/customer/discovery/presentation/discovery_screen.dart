import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/provider_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../services/firestore/data_providers.dart';

enum SortOption { nearest, topRated, lowestFee }

class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  String? _selectedService;
  bool _isListView = true;
  SortOption _sort = SortOption.nearest;
  GoogleMapController? _mapController;
  static const LatLng _defaultLocation = LatLng(31.5204, 74.3587);

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final providersAsync = ref.watch(nearbyProvidersProvider);
    final locationAsync = ref.watch(currentLocationProvider);

    return providersAsync.when(
      data: (providers) {
        var filtered = providers.where((p) {
          if (_selectedService == null) return true;
          final services = (p['services'] as List<dynamic>).cast<String>();
          return services.contains(_selectedService);
        }).toList();

        final position = locationAsync.valueOrNull;
        final userLatLng = position != null ? LatLng(position.latitude, position.longitude) : null;
        filtered.sort((a, b) {
          switch (_sort) {
            case SortOption.nearest:
              final locA = a['location'] as Map<String, dynamic>?;
              final locB = b['location'] as Map<String, dynamic>?;
              if (userLatLng == null || locA == null || locB == null) return 0;
              final distA = calculateDistance(userLatLng.latitude, userLatLng.longitude, (locA['lat'] as num).toDouble(), (locA['lng'] as num).toDouble());
              final distB = calculateDistance(userLatLng.latitude, userLatLng.longitude, (locB['lat'] as num).toDouble(), (locB['lng'] as num).toDouble());
              return distA.compareTo(distB);
            case SortOption.topRated:
              return (b['ratingAvg'] as num).compareTo(a['ratingAvg'] as num);
            case SortOption.lowestFee:
              return (a['visitFee'] as num).compareTo(b['visitFee'] as num);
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
                    : _isListView ? _buildListView(filtered, userLatLng) : _buildMapView(filtered),
              ),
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
        body: Center(
          child: Text(
            'Failed to load providers: $e',
            style: const TextStyle(color: AppColors.error),
          ),
        ),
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

  Widget _buildListView(List<Map<String, dynamic>> providers, LatLng? userLatLng) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      itemCount: providers.length,
      itemBuilder: (context, index) {
        final p = providers[index];
        final services = (p['services'] as List<dynamic>).cast<String>();
        final primaryService = services.isNotEmpty ? services.first : '';
        double distance = (p['serviceRadiusKm'] as num).toDouble();
        if (userLatLng != null) {
          final pLoc = p['location'] as Map<String, dynamic>?;
          if (pLoc != null) {
            distance = calculateDistance(
              userLatLng.latitude, userLatLng.longitude,
              (pLoc['lat'] as num).toDouble(), (pLoc['lng'] as num).toDouble(),
            );
          }
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
          child: ProviderCard(
            name: p['displayName'],
            photoUrl: p['photoUrl'],
            rating: (p['ratingAvg'] as num).toDouble(),
            reviewCount: p['ratingCount'] as int,
            service: AppConstants.serviceCategoryLabels[primaryService] ?? primaryService,
            visitFee: (p['visitFee'] as num).toDouble(),
            distance: distance,
            isOnline: p['isOnline'] as bool,
            verified: p['status'] == 'verified',
            onView: () => context.push('/customer/provider-profile/${p['id']}'),
            onBook: () => context.push('/customer/create-booking', extra: p),
          ),
        );
      },
    );
  }

  Widget _buildMapView(List<Map<String, dynamic>> providers) {
    final markers = providers.asMap().entries.map((entry) {
      final p = entry.value;
      final loc = p['location'] as Map<String, dynamic>?;
      if (loc == null) return null;
      final services = (p['services'] as List<dynamic>).cast<String>();
      return Marker(
        markerId: MarkerId(p['id'] as String),
        position: LatLng(
          (loc['lat'] as num).toDouble(),
          (loc['lng'] as num).toDouble(),
        ),
        infoWindow: InfoWindow(
          title: p['displayName'] as String? ?? '',
          snippet: services.isNotEmpty ? services.first : '',
        ),
        onTap: () => context.push('/customer/provider-profile/${p['id']}'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      );
    }).whereType<Marker>().toSet();

    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: _defaultLocation,
        zoom: 12,
      ),
      markers: markers,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      onMapCreated: (controller) {
        _mapController = controller;
      },
      style: _mapDarkStyle,
    );
  }


}

const String _mapDarkStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [{ "color": "#1A1A18" }]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [{ "color": "#B0AFA8" }]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [{ "color": "#1A1A18" }]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [{ "color": "#2A2A28" }]
  },
  {
    "featureType": "road",
    "elementType": "labels.text.fill",
    "stylers": [{ "color": "#6B6A64" }]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [{ "color": "#222220" }]
  },
  {
    "featureType": "poi",
    "elementType": "geometry",
    "stylers": [{ "color": "#222220" }]
  }
]
''';
