import 'package:flutter/material.dart';
import '../models/saved_location.dart';
import '../services/storage_service.dart';
import '../services/mock_location_service.dart';

class LocationProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();

  List<SavedLocation> _locations = [];
  List<SavedLocation> get locations => _locations;

  SavedLocation? _activeMockLocation;
  SavedLocation? get activeMockLocation => _activeMockLocation;

  bool _isMocking = false;
  bool get isMocking => _isMocking;

  bool _isDeveloperOptionsSetup = false;
  bool get isDeveloperOptionsSetup => _isDeveloperOptionsSetup;

  LocationProvider() {
    _loadLocations();
    checkMockSetup();
  }

  Future<void> _loadLocations() async {
    _locations = await _storageService.getLocations();
    notifyListeners();
  }

  Future<void> checkMockSetup() async {
    _isDeveloperOptionsSetup = await MockLocationService.isMockLocationAppEnabled();
    notifyListeners();
  }

  Future<void> addLocation(SavedLocation location) async {
    await _storageService.insertLocation(location);
    await _loadLocations();
  }

  Future<void> updateLocation(SavedLocation location) async {
    await _storageService.updateLocation(location);
    await _loadLocations();
  }

  Future<void> deleteLocation(int id) async {
    await _storageService.deleteLocation(id);
    if (_activeMockLocation?.id == id) {
      await stopMocking();
    }
    await _loadLocations();
  }

  Future<void> toggleFavorite(SavedLocation location) async {
    final updated = location.copyWith(favorite: !location.favorite);
    await updateLocation(updated);
  }

  Future<void> startMocking(SavedLocation location) async {
    await checkMockSetup();
    if (!_isDeveloperOptionsSetup) {
      throw Exception('Mock location is not enabled in Developer Options');
    }
    await MockLocationService.startMockLocation(location.latitude, location.longitude);
    _activeMockLocation = location;
    _isMocking = true;
    notifyListeners();
  }

  Future<void> stopMocking() async {
    await MockLocationService.stopMockLocation();
    _activeMockLocation = null;
    _isMocking = false;
    notifyListeners();
  }
}
