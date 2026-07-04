import 'package:equatable/equatable.dart';

enum BookingStatus { requested, confirmed, inProgress, awaitingConfirmation, completed, rejected, cancelled }

class BookingAddress extends Equatable {
  final String text;
  final double lat;
  final double lng;

  const BookingAddress({
    required this.text,
    required this.lat,
    required this.lng,
  });

  @override
  List<Object?> get props => [text, lat, lng];
}

class StatusHistoryEntry extends Equatable {
  final BookingStatus status;
  final DateTime at;
  final String by;

  const StatusHistoryEntry({
    required this.status,
    required this.at,
    required this.by,
  });

  @override
  List<Object?> get props => [status, at, by];
}

class Booking extends Equatable {
  final String id;
  final String customerId;
  final String providerId;
  final String customerName;
  final String customerPhone;
  final String providerName;
  final String providerPhone;
  final String? providerPhoto;
  final String service;
  final BookingStatus status;
  final DateTime scheduledAt;
  final BookingAddress address;
  final Map<String, dynamic>? scope;
  final String? notes;
  final double visitFee;
  final double? workFee;
  final double? totalFee;
  final String paymentMethod;
  final String? cancelledBy;
  final String? cancelReason;
  final List<StatusHistoryEntry> statusHistory;
  final DateTime createdAt;

  const Booking({
    required this.id,
    required this.customerId,
    required this.providerId,
    required this.customerName,
    this.customerPhone = '',
    required this.providerName,
    this.providerPhone = '',
    this.providerPhoto,
    required this.service,
    required this.status,
    required this.scheduledAt,
    required this.address,
    this.scope,
    this.notes,
    required this.visitFee,
    this.workFee,
    this.totalFee,
    this.paymentMethod = 'cash',
    this.cancelledBy,
    this.cancelReason,
    this.statusHistory = const [],
    required this.createdAt,
  });

  Booking copyWith({
    String? id,
    String? customerId,
    String? providerId,
    String? customerName,
    String? customerPhone,
    String? providerName,
    String? providerPhone,
    String? providerPhoto,
    String? service,
    BookingStatus? status,
    DateTime? scheduledAt,
    BookingAddress? address,
    Map<String, dynamic>? scope,
    String? notes,
    double? visitFee,
    double? workFee,
    double? totalFee,
    String? paymentMethod,
    String? cancelledBy,
    String? cancelReason,
    List<StatusHistoryEntry>? statusHistory,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      providerId: providerId ?? this.providerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      providerName: providerName ?? this.providerName,
      providerPhone: providerPhone ?? this.providerPhone,
      providerPhoto: providerPhoto ?? this.providerPhoto,
      service: service ?? this.service,
      status: status ?? this.status,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      address: address ?? this.address,
      scope: scope ?? this.scope,
      notes: notes ?? this.notes,
      visitFee: visitFee ?? this.visitFee,
      workFee: workFee ?? this.workFee,
      totalFee: totalFee ?? this.totalFee,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      cancelReason: cancelReason ?? this.cancelReason,
      statusHistory: statusHistory ?? this.statusHistory,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isActive =>
      status == BookingStatus.requested ||
      status == BookingStatus.confirmed ||
      status == BookingStatus.inProgress ||
      status == BookingStatus.awaitingConfirmation;

  bool get isTerminal =>
      status == BookingStatus.completed ||
      status == BookingStatus.rejected ||
      status == BookingStatus.cancelled;

  @override
  List<Object?> get props => [
        id,
        customerId,
        providerId,
        customerName,
        customerPhone,
        providerName,
        providerPhone,
        providerPhoto,
        service,
        status,
        scheduledAt,
        address,
        scope,
        notes,
        visitFee,
        workFee,
        totalFee,
        paymentMethod,
        cancelledBy,
        cancelReason,
        statusHistory,
        createdAt,
      ];
}
