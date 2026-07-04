import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../auth/providers/auth_provider.dart';

class CreateBookingScreen extends ConsumerStatefulWidget {
  const CreateBookingScreen({super.key});

  @override
  ConsumerState<CreateBookingScreen> createState() => _CreateBookingScreenState();
}

class _CreateBookingScreenState extends ConsumerState<CreateBookingScreen> {
  final _scopeController = TextEditingController();

  String? _selectedService;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedSlot;
  Map<String, dynamic>? _providerData;
  LatLng _selectedLocation = const LatLng(31.5204, 74.3587);
  String _addressText = '123 Main Street, Lahore';
  GoogleMapController? _mapController;
  bool _loadingLocation = true;

  final _slots = ['Morning (8-12)', 'Afternoon (12-5)', 'Evening (5-9)'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final extra = GoRouterState.of(context).extra;
      if (extra is Map<String, dynamic>) {
        setState(() {
          _providerData = extra;
          final services = (extra['services'] as List<dynamic>?)?.cast<String>();
          if (services != null && services.isNotEmpty) {
            _selectedService = services.first;
          }
        });
      }
      _detectCurrentLocation();
    });
  }

  Future<void> _detectCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _loadingLocation = false);
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        setState(() => _loadingLocation = false);
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      final loc = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _selectedLocation = loc;
        _addressText = '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
        _loadingLocation = false;
      });
      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(loc, 14));
    } catch (_) {
      setState(() => _loadingLocation = false);
    }
  }

  @override
  void dispose() {
    _scopeController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: AppColors.accent,
                    surface: AppColors.bgSecondary,
                    onPrimary: AppColors.bgPrimary,
                  )
                : ColorScheme.light(
                    primary: AppColors.accent,
                    surface: AppColors.bgSecondary,
                    onPrimary: AppColors.bgPrimary,
                  ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (_selectedService == null) {
      AppSnackbar.show(context, 'Please select a service', type: SnackbarType.error);
      return;
    }
    if (_scopeController.text.trim().isEmpty) {
      AppSnackbar.show(context, 'Please describe the scope of work', type: SnackbarType.error);
      return;
    }
    if (_selectedSlot == null) {
      AppSnackbar.show(context, 'Please select a time slot', type: SnackbarType.error);
      return;
    }

    final user = ref.read(authProvider).user;
    if (user == null) return;

    final providerName = _providerData?['displayName'] ?? 'Unknown';
    final visitFee = (_providerData?['visitFee'] as num?)?.toDouble() ?? 0.0;
    final providerId = _providerData?['id'] ?? '';

    final scheduledAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedSlot == _slots[0] ? 10 : _selectedSlot == _slots[1] ? 14 : 18,
    );

    final svc = ref.read(dataServiceProvider);
    final booking = await svc.createBooking(
      customerId: user.id,
      customerName: user.name,
      customerPhone: user.phone,
      providerId: providerId,
      providerName: providerName,
      providerPhoto: _providerData?['photoUrl'] as String?,
      providerPhone: _providerData?['phone'] as String? ?? '',
      service: _selectedService!,
      scheduledAt: scheduledAt,
      addressText: _addressText,
      addressLat: _selectedLocation.latitude,
      addressLng: _selectedLocation.longitude,
      scope: {'work': _scopeController.text.trim()},
      notes: null,
      visitFee: visitFee,
    );

    ref.invalidate(customerBookingsMapProvider);
    ref.invalidate(providerBookingsMapProvider);

    AppSnackbar.show(context, 'Booking request submitted!', type: SnackbarType.success);

    context.push('/customer/booking/${booking.id}');
  }

  @override
  Widget build(BuildContext context) {
    final services = (_providerData?['services'] as List<dynamic>?)?.cast<String>() ?? AppConstants.serviceCategories;
    final visitFee = (_providerData?['visitFee'] as num?)?.toDouble() ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Create Booking'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        children: [
          _sectionTitle('1. Select Service'),
          const SizedBox(height: AppConstants.spacingSm),
          DropdownButtonFormField<String>(
            initialValue: _selectedService,
            dropdownColor: AppColors.bgTertiary,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.bgTertiary,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                borderSide: BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            style: TextStyle(color: AppColors.textPrimary),
            items: services.map((s) {
              return DropdownMenuItem(
                value: s,
                child: Text(AppConstants.serviceCategoryLabels[s] ?? s),
              );
            }).toList(),
            onChanged: (v) => setState(() => _selectedService = v),
          ),
          const SizedBox(height: AppConstants.spacingXl),

          _sectionTitle('2. Scope of Work'),
          const SizedBox(height: AppConstants.spacingSm),
          if (_selectedService != null) ...[
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
              ),
              child: Text(
                _getPromptForService(_selectedService!),
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
          ],
          AppTextField(
            label: 'Describe the work needed',
            hint: 'e.g., Fix leaking pipe under kitchen sink',
            controller: _scopeController,
            maxLines: 4,
          ),
          const SizedBox(height: AppConstants.spacingXl),

          _sectionTitle('3. Location'),
          const SizedBox(height: AppConstants.spacingSm),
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
                Row(
                  children: [
                    Icon(LucideIcons.mapPin, size: 16, color: AppColors.accent),
                    const SizedBox(width: AppConstants.spacingSm),
                    Expanded(
                      child: _loadingLocation
                          ? Row(
                              children: [
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent),
                                ),
                                const SizedBox(width: AppConstants.spacingSm),
                                Text(
                                  'Detecting your location...',
                                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                                ),
                              ],
                            )
                          : Text(
                              _addressText,
                              style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                            ),
                    ),
                    if (!_loadingLocation)
                      GestureDetector(
                        onTap: _detectCurrentLocation,
                        child: Icon(LucideIcons.locateFixed, size: 18, color: AppColors.accent),
                      ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingMd),
                SizedBox(
                  height: 180,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _selectedLocation,
                        zoom: 14,
                      ),
                      onMapCreated: (controller) {
                        _mapController = controller;
                      },
                      markers: {
                        Marker(
                          markerId: const MarkerId('selected_location'),
                          position: _selectedLocation,
                          draggable: true,
                          onDragEnd: (newPos) {
                            setState(() {
                              _selectedLocation = newPos;
                              _addressText = '${newPos.latitude.toStringAsFixed(4)}, ${newPos.longitude.toStringAsFixed(4)}';
                            });
                          },
                        ),
                      },
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      style: Theme.of(context).brightness == Brightness.dark ? _mapDarkStyle : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingXl),

          _sectionTitle('4. Date & Time'),
          const SizedBox(height: AppConstants.spacingSm),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.all(AppConstants.spacingLg),
              decoration: BoxDecoration(
                color: AppColors.bgSecondary,
                borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.calendar, size: 20, color: AppColors.accent),
                  const SizedBox(width: AppConstants.spacingMd),
                  Text(
                    '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                    style: TextStyle(fontSize: 16, color: AppColors.textPrimary),
                  ),
                  const Spacer(),
                  Icon(LucideIcons.chevronDown, size: 18, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingSm,
            children: _slots.map((slot) {
              final selected = _selectedSlot == slot;
              return GestureDetector(
                onTap: () => setState(() => _selectedSlot = slot),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.accent : AppColors.bgTertiary,
                    borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                    border: Border.all(
                      color: selected ? AppColors.accent : AppColors.border,
                    ),
                  ),
                  child: Text(
                    slot,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: selected ? AppColors.bgPrimary : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppConstants.spacingXl),

          _sectionTitle('5. Materials'),
          const SizedBox(height: AppConstants.spacingSm),
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingLg),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.info, size: 20, color: AppColors.warning),
                const SizedBox(width: AppConstants.spacingMd),
                Expanded(
                  child: Text(
                    'You provide installation parts/materials; the provider brings tools only.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingXl),

          _sectionTitle('6. Summary'),
          const SizedBox(height: AppConstants.spacingSm),
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingLg),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _summaryRow('Service', _selectedService != null ? (AppConstants.serviceCategoryLabels[_selectedService] ?? _selectedService!) : 'Not selected'),
                Divider(color: AppColors.border, height: AppConstants.spacingXl),
                _summaryRow('Visit Fee', visitFee > 0 ? 'Rs. ${visitFee.toStringAsFixed(0)}' : 'N/A'),
                Divider(color: AppColors.border, height: AppConstants.spacingXl),
                _summaryRow('Work Fee', 'TBD on completion'),
                Divider(color: AppColors.border, height: AppConstants.spacingXl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    Text(
                      visitFee > 0 ? 'Rs. ${visitFee.toStringAsFixed(0)}' : 'N/A',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingXxl),
          AppButton(
            label: 'Submit Request',
            onPressed: _submit,
            icon: LucideIcons.send,
          ),
          const SizedBox(height: AppConstants.spacingXl),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        Text(value, style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
      ],
    );
  }

  String _getPromptForService(String service) {
    switch (service) {
      case 'plumbing':
        return '💡 Describe the issue: Is it a leak, clog, or installation? Which fixture?';
      case 'electrical':
        return '💡 Describe the issue: Is it wiring, switch/outlet, or installation?';
      case 'car_cleaning':
        return '💡 Describe the service: exterior wash, interior cleaning, or detailing?';
      case 'carpentry':
        return '💡 Describe the work: furniture repair, custom build, or installation?';
      case 'painting':
        return '💡 Describe the work: room size, wall condition, and preferred paint type?';
      case 'gardening':
        return '💡 Describe the work: lawn care, pruning, landscaping, or cleanup?';
      default:
        return '💡 Please describe the work you need done.';
    }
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
