import 'package:flutter/material.dart';
import 'package:package_tracker/models/package_model.dart';
import 'package:package_tracker/services/package_service.dart';
import 'package:package_tracker/services/storage_service.dart';

class PackageProvider with ChangeNotifier {
  final PackageService _packageService = PackageService();
  final StorageService _storageService = StorageService();

  List<Package> _packages = [];
  List<Package> _filteredPackages = [];
  bool _isLoading = false;
  String _searchQuery = '';
  PackageStatus? _statusFilter;
  Carrier? _carrierFilter;

  List<Package> get packages => _filteredPackages;
  List<Package> get allPackages => _packages;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  PackageStatus? get statusFilter => _statusFilter;
  Carrier? get carrierFilter => _carrierFilter;

  int get totalPackages => _packages.length;
  int get inTransitPackages => _packages.where((p) => p.status == PackageStatus.inTransit).length;
  int get deliveredPackages => _packages.where((p) => p.status == PackageStatus.delivered).length;
  int get pendingPackages => _packages.where((p) => p.status == PackageStatus.pending).length;

  PackageProvider() {
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    _isLoading = true;
    notifyListeners();

    try {
      _packages = await _storageService.getPackages();
      _applyFilters();
    } catch (e) {
      debugPrint('Error loading packages: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPackage(Package package) async {
    try {
      await _storageService.savePackage(package);
      _packages.add(package);
      _applyFilters();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding package: $e');
    }
  }

  Future<void> updatePackage(Package package) async {
    try {
      await _storageService.updatePackage(package);
      final index = _packages.indexWhere((p) => p.id == package.id);
      if (index != -1) {
        _packages[index] = package;
        _applyFilters();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating package: $e');
    }
  }

  Future<void> deletePackage(String packageId) async {
    try {
      await _storageService.deletePackage(packageId);
      _packages.removeWhere((p) => p.id == packageId);
      _applyFilters();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting package: $e');
    }
  }

  Future<void> refreshPackage(String packageId) async {
    try {
      final package = _packages.firstWhere((p) => p.id == packageId);
      final updatedPackage = await _packageService.fetchTrackingInfo(package.trackingNumber);
      if (updatedPackage != null) {
        await updatePackage(updatedPackage);
      }
    } catch (e) {
      debugPrint('Error refreshing package: $e');
    }
  }

  Future<void> refreshAllPackages() async {
    _isLoading = true;
    notifyListeners();

    try {
      for (final package in _packages) {
        if (package.status != PackageStatus.delivered) {
          final updatedPackage = await _packageService.fetchTrackingInfo(package.trackingNumber);
          if (updatedPackage != null) {
            final index = _packages.indexWhere((p) => p.id == package.id);
            if (index != -1) {
              _packages[index] = updatedPackage;
            }
          }
        }
      }
      await _storageService.savePackages(_packages);
      _applyFilters();
    } catch (e) {
      debugPrint('Error refreshing packages: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setStatusFilter(PackageStatus? status) {
    _statusFilter = status;
    _applyFilters();
    notifyListeners();
  }

  void setCarrierFilter(Carrier? carrier) {
    _carrierFilter = carrier;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    _carrierFilter = null;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredPackages = _packages.where((package) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!package.name.toLowerCase().contains(query) &&
            !package.trackingNumber.toLowerCase().contains(query) &&
            !package.description.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Status filter
      if (_statusFilter != null && package.status != _statusFilter) {
        return false;
      }

      // Carrier filter
      if (_carrierFilter != null && package.carrier != _carrierFilter) {
        return false;
      }

      return true;
    }).toList();

    // Sort by creation date (newest first)
    _filteredPackages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Package? getPackageById(String id) {
    try {
      return _packages.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Package> getPackagesByStatus(PackageStatus status) {
    return _packages.where((p) => p.status == status).toList();
  }

  List<Package> getRecentPackages({int limit = 5}) {
    final sortedPackages = List<Package>.from(_packages);
    sortedPackages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sortedPackages.take(limit).toList();
  }

  List<Package> getUpcomingDeliveries() {
    final now = DateTime.now();
    return _packages.where((p) {
      return p.estimatedDelivery != null &&
          p.estimatedDelivery!.isAfter(now) &&
          p.status != PackageStatus.delivered;
    }).toList();
  }
}