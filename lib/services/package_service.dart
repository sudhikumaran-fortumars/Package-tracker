import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:package_tracker/models/package_model.dart';

class PackageService {
  static const String _baseUrl = 'https://api.package-tracker.com'; // Mock API

  Future<Package?> fetchTrackingInfo(String trackingNumber) async {
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));

      // Mock API response
      final response = await _mockApiCall(trackingNumber);
      
      if (response != null) {
        return _parsePackageFromApi(response);
      }
      
      return null;
    } catch (e) {
      print('Error fetching tracking info: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> _mockApiCall(String trackingNumber) async {
    // Simulate different responses based on tracking number patterns
    final random = Random();
    
    // Mock successful response
    if (random.nextBool()) {
      return {
        'trackingNumber': trackingNumber,
        'status': 'inTransit',
        'carrier': 'ups',
        'events': [
          {
            'id': '1',
            'timestamp': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
            'location': 'New York, NY',
            'description': 'Package picked up',
            'status': 'pending'
          },
          {
            'id': '2',
            'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
            'location': 'Philadelphia, PA',
            'description': 'Package in transit',
            'status': 'inTransit'
          },
          {
            'id': '3',
            'timestamp': DateTime.now().toIso8601String(),
            'location': 'Baltimore, MD',
            'description': 'Package arrived at destination facility',
            'status': 'inTransit'
          }
        ],
        'estimatedDelivery': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
        'carrierInfo': {
          'name': 'UPS',
          'phone': '1-800-742-5877',
          'website': 'https://www.ups.com'
        }
      };
    }
    
    return null;
  }

  Package _parsePackageFromApi(Map<String, dynamic> data) {
    final events = (data['events'] as List)
        .map((e) => TrackingEvent.fromJson(e))
        .toList();

    return Package(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      trackingNumber: data['trackingNumber'],
      name: 'Package ${data['trackingNumber']}',
      description: 'Package from ${data['carrier']?.toString().toUpperCase()}',
      carrier: Carrier.values.firstWhere(
        (c) => c.toString().split('.').last == data['carrier'],
        orElse: () => Carrier.other,
      ),
      status: PackageStatus.values.firstWhere(
        (s) => s.toString().split('.').last == data['status'],
        orElse: () => PackageStatus.pending,
      ),
      trackingEvents: events,
      createdAt: DateTime.now(),
      estimatedDelivery: data['estimatedDelivery'] != null
          ? DateTime.parse(data['estimatedDelivery'])
          : null,
    );
  }

  Future<List<Package>> searchPackages(String query) async {
    // Mock search results
    await Future.delayed(const Duration(seconds: 1));
    
    final mockPackages = List.generate(5, (index) => _generateMockPackage(index));
    return mockPackages.where((p) => 
      p.name.toLowerCase().contains(query.toLowerCase()) ||
      p.trackingNumber.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  Package _generateMockPackage(int index) {
    final carriers = Carrier.values;
    final statuses = PackageStatus.values;
    final random = Random();
    
    return Package(
      id: 'mock_$index',
      trackingNumber: '1Z${Random().nextInt(999999999)}',
      name: 'Package $index',
      description: 'Mock package description',
      carrier: carriers[random.nextInt(carriers.length)],
      status: statuses[random.nextInt(statuses.length)],
      trackingEvents: [],
      createdAt: DateTime.now().subtract(Duration(days: random.nextInt(30))),
      estimatedDelivery: DateTime.now().add(Duration(days: random.nextInt(7))),
    );
  }

  Future<bool> validateTrackingNumber(String trackingNumber) async {
    // Mock validation
    await Future.delayed(const Duration(milliseconds: 500));
    return trackingNumber.length >= 10;
  }

  Future<Map<String, dynamic>?> getCarrierInfo(String trackingNumber) async {
    // Mock carrier info
    await Future.delayed(const Duration(milliseconds: 500));
    
    return {
      'name': 'UPS',
      'phone': '1-800-742-5877',
      'website': 'https://www.ups.com',
      'logo': 'assets/images/ups_logo.png'
    };
  }
}