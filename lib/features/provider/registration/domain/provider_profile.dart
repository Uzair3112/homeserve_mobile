import 'package:equatable/equatable.dart';

enum ProviderStatus { pendingVerification, verified, blocked, rejected }

class WorkingHours extends Equatable {
  final String open;
  final String close;
  final bool isOff;

  const WorkingHours({
    required this.open,
    required this.close,
    this.isOff = false,
  });

  @override
  List<Object?> get props => [open, close, isOff];
}

class ProviderLocation extends Equatable {
  final double lat;
  final double lng;

  const ProviderLocation({required this.lat, required this.lng});

  @override
  List<Object?> get props => [lat, lng];
}

class ProviderProfile extends Equatable {
  final String id;
  final String displayName;
  final String? photoUrl;
  final String phone;
  final String email;
  final String? bio;
  final List<String> services;
  final Map<String, double> fees;
  final Map<String, WorkingHours> workingHours;
  final int serviceRadiusKm;
  final ProviderLocation? location;
  final String? geohash;
  final ProviderStatus status;
  final bool isOnline;
  final double ratingAvg;
  final int ratingCount;
  final List<DateTime> cancelWindow;
  final DateTime? blockedUntil;
  final List<String> verificationDocs;
  final DateTime createdAt;

  const ProviderProfile({
    required this.id,
    required this.displayName,
    this.photoUrl,
    required this.phone,
    required this.email,
    this.bio,
    required this.services,
    required this.fees,
    required this.workingHours,
    required this.serviceRadiusKm,
    this.location,
    this.geohash,
    this.status = ProviderStatus.pendingVerification,
    this.isOnline = false,
    this.ratingAvg = 0.0,
    this.ratingCount = 0,
    this.cancelWindow = const [],
    this.blockedUntil,
    this.verificationDocs = const [],
    required this.createdAt,
  });

  ProviderProfile copyWith({
    String? id,
    String? displayName,
    String? photoUrl,
    String? phone,
    String? email,
    String? bio,
    List<String>? services,
    Map<String, double>? fees,
    Map<String, WorkingHours>? workingHours,
    int? serviceRadiusKm,
    ProviderLocation? location,
    String? geohash,
    ProviderStatus? status,
    bool? isOnline,
    double? ratingAvg,
    int? ratingCount,
    List<DateTime>? cancelWindow,
    DateTime? blockedUntil,
    List<String>? verificationDocs,
    DateTime? createdAt,
  }) {
    return ProviderProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      services: services ?? this.services,
      fees: fees ?? this.fees,
      workingHours: workingHours ?? this.workingHours,
      serviceRadiusKm: serviceRadiusKm ?? this.serviceRadiusKm,
      location: location ?? this.location,
      geohash: geohash ?? this.geohash,
      status: status ?? this.status,
      isOnline: isOnline ?? this.isOnline,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      ratingCount: ratingCount ?? this.ratingCount,
      cancelWindow: cancelWindow ?? this.cancelWindow,
      blockedUntil: blockedUntil ?? this.blockedUntil,
      verificationDocs: verificationDocs ?? this.verificationDocs,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        displayName,
        photoUrl,
        phone,
        email,
        bio,
        services,
        fees,
        workingHours,
        serviceRadiusKm,
        location,
        geohash,
        status,
        isOnline,
        ratingAvg,
        ratingCount,
        cancelWindow,
        blockedUntil,
        verificationDocs,
        createdAt,
      ];
}
