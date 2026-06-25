import 'package:equatable/equatable.dart';

enum ComplaintStatus { open, resolved, dismissed }

class Complaint extends Equatable {
  final String id;
  final String bookingId;
  final String customerId;
  final String providerId;
  final String description;
  final List<String> attachments;
  final ComplaintStatus status;
  final String? adminNote;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  const Complaint({
    required this.id,
    required this.bookingId,
    required this.customerId,
    required this.providerId,
    required this.description,
    this.attachments = const [],
    this.status = ComplaintStatus.open,
    this.adminNote,
    required this.createdAt,
    this.resolvedAt,
  });

  Complaint copyWith({
    String? id,
    String? bookingId,
    String? customerId,
    String? providerId,
    String? description,
    List<String>? attachments,
    ComplaintStatus? status,
    String? adminNote,
    DateTime? createdAt,
    DateTime? resolvedAt,
  }) {
    return Complaint(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      customerId: customerId ?? this.customerId,
      providerId: providerId ?? this.providerId,
      description: description ?? this.description,
      attachments: attachments ?? this.attachments,
      status: status ?? this.status,
      adminNote: adminNote ?? this.adminNote,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        bookingId,
        customerId,
        providerId,
        description,
        attachments,
        status,
        adminNote,
        createdAt,
        resolvedAt,
      ];
}
