import 'package:equatable/equatable.dart';

class Rating extends Equatable {
  final String id;
  final String bookingId;
  final String customerId;
  final String customerName;
  final String providerId;
  final String providerName;
  final int stars;
  final String? review;
  final DateTime createdAt;

  const Rating({
    required this.id,
    required this.bookingId,
    required this.customerId,
    required this.customerName,
    required this.providerId,
    required this.providerName,
    required this.stars,
    this.review,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        bookingId,
        customerId,
        customerName,
        providerId,
        providerName,
        stars,
        review,
        createdAt,
      ];
}
