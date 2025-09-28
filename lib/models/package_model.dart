import 'package:flutter/material.dart';

enum PackageStatus {
  pending,
  inTransit,
  outForDelivery,
  delivered,
  exception,
  returned,
}

enum Carrier {
  ups,
  fedex,
  usps,
  dhl,
  amazon,
  other,
}

class TrackingEvent {
  final String id;
  final DateTime timestamp;
  final String location;
  final String description;
  final PackageStatus status;

  TrackingEvent({
    required this.id,
    required this.timestamp,
    required this.location,
    required this.description,
    required this.status,
  });

  factory TrackingEvent.fromJson(Map<String, dynamic> json) {
    return TrackingEvent(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      location: json['location'],
      description: json['description'],
      status: PackageStatus.values.firstWhere(
        (e) => e.toString() == 'PackageStatus.${json['status']}',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'location': location,
      'description': description,
      'status': status.toString().split('.').last,
    };
  }
}

class Package {
  final String id;
  final String trackingNumber;
  final String name;
  final String description;
  final Carrier carrier;
  final PackageStatus status;
  final List<TrackingEvent> trackingEvents;
  final DateTime createdAt;
  final DateTime? estimatedDelivery;
  final DateTime? deliveredAt;
  final String? recipientName;
  final String? recipientAddress;
  final String? senderName;
  final String? senderAddress;
  final double? weight;
  final String? dimensions;
  final String? serviceType;
  final String? notes;

  Package({
    required this.id,
    required this.trackingNumber,
    required this.name,
    required this.description,
    required this.carrier,
    required this.status,
    required this.trackingEvents,
    required this.createdAt,
    this.estimatedDelivery,
    this.deliveredAt,
    this.recipientName,
    this.recipientAddress,
    this.senderName,
    this.senderAddress,
    this.weight,
    this.dimensions,
    this.serviceType,
    this.notes,
  });

  factory Package.fromJson(Map<String, dynamic> json) {
    return Package(
      id: json['id'],
      trackingNumber: json['trackingNumber'],
      name: json['name'],
      description: json['description'],
      carrier: Carrier.values.firstWhere(
        (e) => e.toString() == 'Carrier.${json['carrier']}',
      ),
      status: PackageStatus.values.firstWhere(
        (e) => e.toString() == 'PackageStatus.${json['status']}',
      ),
      trackingEvents: (json['trackingEvents'] as List)
          .map((e) => TrackingEvent.fromJson(e))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      estimatedDelivery: json['estimatedDelivery'] != null
          ? DateTime.parse(json['estimatedDelivery'])
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.parse(json['deliveredAt'])
          : null,
      recipientName: json['recipientName'],
      recipientAddress: json['recipientAddress'],
      senderName: json['senderName'],
      senderAddress: json['senderAddress'],
      weight: json['weight']?.toDouble(),
      dimensions: json['dimensions'],
      serviceType: json['serviceType'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trackingNumber': trackingNumber,
      'name': name,
      'description': description,
      'carrier': carrier.toString().split('.').last,
      'status': status.toString().split('.').last,
      'trackingEvents': trackingEvents.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'estimatedDelivery': estimatedDelivery?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'recipientName': recipientName,
      'recipientAddress': recipientAddress,
      'senderName': senderName,
      'senderAddress': senderAddress,
      'weight': weight,
      'dimensions': dimensions,
      'serviceType': serviceType,
      'notes': notes,
    };
  }

  Package copyWith({
    String? id,
    String? trackingNumber,
    String? name,
    String? description,
    Carrier? carrier,
    PackageStatus? status,
    List<TrackingEvent>? trackingEvents,
    DateTime? createdAt,
    DateTime? estimatedDelivery,
    DateTime? deliveredAt,
    String? recipientName,
    String? recipientAddress,
    String? senderName,
    String? senderAddress,
    double? weight,
    String? dimensions,
    String? serviceType,
    String? notes,
  }) {
    return Package(
      id: id ?? this.id,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      name: name ?? this.name,
      description: description ?? this.description,
      carrier: carrier ?? this.carrier,
      status: status ?? this.status,
      trackingEvents: trackingEvents ?? this.trackingEvents,
      createdAt: createdAt ?? this.createdAt,
      estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      recipientName: recipientName ?? this.recipientName,
      recipientAddress: recipientAddress ?? this.recipientAddress,
      senderName: senderName ?? this.senderName,
      senderAddress: senderAddress ?? this.senderAddress,
      weight: weight ?? this.weight,
      dimensions: dimensions ?? this.dimensions,
      serviceType: serviceType ?? this.serviceType,
      notes: notes ?? this.notes,
    );
  }
}

extension PackageStatusExtension on PackageStatus {
  String get displayName {
    switch (this) {
      case PackageStatus.pending:
        return 'Pending';
      case PackageStatus.inTransit:
        return 'In Transit';
      case PackageStatus.outForDelivery:
        return 'Out for Delivery';
      case PackageStatus.delivered:
        return 'Delivered';
      case PackageStatus.exception:
        return 'Exception';
      case PackageStatus.returned:
        return 'Returned';
    }
  }

  Color get color {
    switch (this) {
      case PackageStatus.pending:
        return Colors.orange;
      case PackageStatus.inTransit:
        return Colors.blue;
      case PackageStatus.outForDelivery:
        return Colors.purple;
      case PackageStatus.delivered:
        return Colors.green;
      case PackageStatus.exception:
        return Colors.red;
      case PackageStatus.returned:
        return Colors.grey;
    }
  }

  IconData get icon {
    switch (this) {
      case PackageStatus.pending:
        return Icons.schedule;
      case PackageStatus.inTransit:
        return Icons.local_shipping;
      case PackageStatus.outForDelivery:
        return Icons.delivery_dining;
      case PackageStatus.delivered:
        return Icons.check_circle;
      case PackageStatus.exception:
        return Icons.error;
      case PackageStatus.returned:
        return Icons.undo;
    }
  }
}

extension CarrierExtension on Carrier {
  String get displayName {
    switch (this) {
      case Carrier.ups:
        return 'UPS';
      case Carrier.fedex:
        return 'FedEx';
      case Carrier.usps:
        return 'USPS';
      case Carrier.dhl:
        return 'DHL';
      case Carrier.amazon:
        return 'Amazon';
      case Carrier.other:
        return 'Other';
    }
  }

  String get logoPath {
    switch (this) {
      case Carrier.ups:
        return 'assets/images/ups_logo.png';
      case Carrier.fedex:
        return 'assets/images/fedex_logo.png';
      case Carrier.usps:
        return 'assets/images/usps_logo.png';
      case Carrier.dhl:
        return 'assets/images/dhl_logo.png';
      case Carrier.amazon:
        return 'assets/images/amazon_logo.png';
      case Carrier.other:
        return 'assets/images/other_logo.png';
    }
  }
}