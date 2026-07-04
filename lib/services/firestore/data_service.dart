import '../../features/customer/booking/domain/booking.dart';
import '../../features/customer/complaints/domain/complaint.dart';
import '../../features/customer/ratings/domain/rating.dart';
import '../../features/provider/registration/domain/provider_profile.dart';
import '../../features/shared/notifications/domain/app_notification.dart';

abstract class DataService {
  Future<List<ProviderProfile>> getProviders();
  Future<ProviderProfile?> getProviderById(String id);
  Future<List<ProviderProfile>> getVerifiedProvidersByService(String service);
  Future<List<ProviderProfile>> getProvidersNearLocation(double lat, double lng, double radiusKm);

  Future<List<Booking>> getBookingsForCustomer(String customerId);
  Future<List<Booking>> getBookingsForProvider(String providerId);
  Stream<List<Booking>> watchBookingsForCustomer(String customerId);
  Stream<List<Booking>> watchBookingsForProvider(String providerId);
  Future<Booking?> getBookingById(String id);
  Stream<Booking?> watchBookingById(String id);
  Future<Booking> createBooking({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required String providerId,
    required String providerName,
    String? providerPhoto,
    required String providerPhone,
    required String service,
    required DateTime scheduledAt,
    required String addressText,
    required double addressLat,
    required double addressLng,
    Map<String, dynamic>? scope,
    String? notes,
    required double visitFee,
  });
  Future<void> updateBookingStatus(String bookingId, String status, {double? workFee, String? cancelledBy, String? cancelReason});

  Future<List<Rating>> getRatingsForProvider(String providerId);
  Future<Rating?> getRatingForBooking(String bookingId, String customerId);
  Future<void> createRating({
    required String bookingId,
    required String customerId,
    required String customerName,
    required String providerId,
    required String providerName,
    required int stars,
    String? review,
  });

  Future<List<Complaint>> getComplaintsForCustomer(String customerId);
  Future<void> createComplaint({
    required String bookingId,
    required String customerId,
    required String providerId,
    required String description,
    List<String> attachments,
  });

  Future<List<AppNotification>> getNotificationsForUser(String userId);
  Future<void> markNotificationRead(String userId, String notificationId);

  Future<void> updateProviderProfile(String providerId, Map<String, dynamic> updates);
  Future<void> createProviderProfile(ProviderProfile profile);
  Future<void> updateCustomerProfile(String userId, Map<String, dynamic> updates);
  Future<void> deleteUserAccount(String userId, String role);
}
