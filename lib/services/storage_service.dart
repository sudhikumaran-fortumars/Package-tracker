import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_tracker/models/package_model.dart';

class StorageService {
  static const String _packagesKey = 'packages';

  Future<List<Package>> getPackages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final packagesJson = prefs.getStringList(_packagesKey) ?? [];
      
      return packagesJson
          .map((json) => Package.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      print('Error loading packages: $e');
      return [];
    }
  }

  Future<void> savePackage(Package package) async {
    try {
      final packages = await getPackages();
      packages.add(package);
      await savePackages(packages);
    } catch (e) {
      print('Error saving package: $e');
    }
  }

  Future<void> savePackages(List<Package> packages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final packagesJson = packages
          .map((p) => jsonEncode(p.toJson()))
          .toList();
      
      await prefs.setStringList(_packagesKey, packagesJson);
    } catch (e) {
      print('Error saving packages: $e');
    }
  }

  Future<void> updatePackage(Package package) async {
    try {
      final packages = await getPackages();
      final index = packages.indexWhere((p) => p.id == package.id);
      
      if (index != -1) {
        packages[index] = package;
        await savePackages(packages);
      }
    } catch (e) {
      print('Error updating package: $e');
    }
  }

  Future<void> deletePackage(String packageId) async {
    try {
      final packages = await getPackages();
      packages.removeWhere((p) => p.id == packageId);
      await savePackages(packages);
    } catch (e) {
      print('Error deleting package: $e');
    }
  }

  Future<void> clearAllPackages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_packagesKey);
    } catch (e) {
      print('Error clearing packages: $e');
    }
  }
}