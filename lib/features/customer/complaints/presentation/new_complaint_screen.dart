import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../../services/firestore/data_service.dart';
import '../../../auth/providers/auth_provider.dart';

class NewComplaintScreen extends ConsumerStatefulWidget {
  const NewComplaintScreen({super.key});

  @override
  ConsumerState<NewComplaintScreen> createState() => _NewComplaintScreenState();
}

class _NewComplaintScreenState extends ConsumerState<NewComplaintScreen> {
  final _descriptionController = TextEditingController();
  String? _selectedBookingId;
  int _photoCount = 0;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _addPhotos() {
    AppSnackbar.show(context, 'Photo picker coming soon', type: SnackbarType.info);
    setState(() => _photoCount = (_photoCount + 1) % 4);
  }

  Future<void> _submit() async {
    if (_selectedBookingId == null) {
      AppSnackbar.show(context, 'Please select a booking', type: SnackbarType.error);
      return;
    }
    if (_descriptionController.text.trim().isEmpty) {
      AppSnackbar.show(context, 'Please describe your issue', type: SnackbarType.error);
      return;
    }

    final user = ref.read(authProvider).user;
    if (user == null) return;

    final bookings = ref.read(customerBookingsMapProvider).valueOrNull ?? [];
    final booking = bookings.where((b) => b['id'] == _selectedBookingId).firstOrNull;

    final svc = ref.read(dataServiceProvider);
    await svc.createComplaint(
      bookingId: _selectedBookingId!,
      customerId: user.id,
      providerId: booking?['providerId'] ?? '',
      description: _descriptionController.text.trim(),
      attachments: List.generate(_photoCount, (i) => 'photo_$i'),
    );

    AppSnackbar.show(context, 'Complaint filed successfully', type: SnackbarType.success);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final bookings = ref.watch(customerBookingsMapProvider).valueOrNull ?? [];
    final customerId = user?.id ?? '';

    final completedBookings = bookings.where((b) =>
      b['customerId'] == customerId && b['status'] == 'completed'
    ).toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('File Complaint'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        children: [
          const Text(
            'Select Booking',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          DropdownButtonFormField<String>(
            initialValue: _selectedBookingId,
            dropdownColor: AppColors.bgTertiary,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.bgTertiary,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            style: const TextStyle(color: AppColors.textPrimary),
            hint: const Text('Select a completed booking', style: TextStyle(color: AppColors.textMuted)),
            items: completedBookings.map<DropdownMenuItem<String>>((b) {
              return DropdownMenuItem<String>(
                value: b['id'] as String,
                child: Text(AppConstants.serviceCategoryLabels[b['service']] ?? b['service']),
              );
            }).toList(),
            onChanged: (v) => setState(() => _selectedBookingId = v),
          ),
          const SizedBox(height: AppConstants.spacingXl),

          AppTextField(
            label: 'Describe your issue',
            hint: 'Please provide details about the problem...',
            controller: _descriptionController,
            maxLines: 5,
          ),
          const SizedBox(height: AppConstants.spacingXl),

          Row(
            children: [
              AppButton(
                label: _photoCount > 0 ? 'Add Photos ($_photoCount selected)' : 'Add Photos',
                variant: AppButtonVariant.outline,
                onPressed: _addPhotos,
                icon: LucideIcons.camera,
                width: 200,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingXxl),

          AppButton(
            label: 'Submit',
            onPressed: _submit,
            icon: LucideIcons.send,
          ),
        ],
      ),
    );
  }
}
