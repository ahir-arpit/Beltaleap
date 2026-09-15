import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:salon_app/model/service_model.dart';


import '../services/api_services.dart';
import '../services/shop_service.dart';

class AddServicecontroller extends ChangeNotifier {
  // ───────────────── STATE ─────────────────

  List<ServiceProductItem> _items = [];

  bool _isLoading = false;
  String? _error;

  String _selectedType = 'all';
  String _selectedCategory = 'All Categories';
  String _searchQuery = '';

  int _currentNavIndex = 4;

  File? _selectedImage;

  // ───────────────── GETTERS ─────────────────

  List<ServiceProductItem> get items => _items;

  bool get isLoading => _isLoading;

  String? get error => _error;

  String get selectedType => _selectedType;

  String get selectedCategory => _selectedCategory;

  int get currentNavIndex => _currentNavIndex;

  File? get selectedImage => _selectedImage;

  // ───────────────── COUNTS ─────────────────

  int get serviceCount =>
      _items.where((e) => e.type == 'service').length;

  int get productCount =>
      _items.where((e) => e.type == 'product').length;

  int get packageCount =>
      _items.where((e) => e.type == 'package').length;

  // ───────────────── FILTERED ITEMS ─────────────────

  List<ServiceProductItem> get filteredItems {
    List<ServiceProductItem> result = List.from(_items);

    // Type filter
    if (_selectedType != 'all') {
      result = result
          .where((e) => e.type == _selectedType)
          .toList();
    }

    // Category filter
    if (_selectedCategory != 'All Categories') {
      result = result.where((e) {
        return e.category.toLowerCase() ==
                _selectedCategory.toLowerCase();
      }).toList();
    }

    // Search
    if (_searchQuery.isNotEmpty) {
      result = result.where((e) {
        return e.name
            .toLowerCase()
            .contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return result;
  }

  // ───────────────── INIT ─────────────────

  Future<void> init() async {
    await fetchItems();
  }

  // ───────────────── FETCH ITEMS ─────────────────

  Future<void> fetchItems() async {
    _isLoading = true;
    _error = null;

    notifyListeners();

    try {
      _items = await ApiService.getServices();
    } catch (e) {
      _error = e.toString();

      if (kDebugMode) {
        print('fetchItems error: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // ───────────────── FILTER ACTIONS ─────────────────

  void selectType(String type) {
    _selectedType = type;
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void onSearchChanged(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  // ───────────────── ADD ITEM ─────────────────

  Future<void> addItem({
    required String name,
    required double price,
    required String type,
    required String category,
    String? badge,
    int? durationMinutes,
    String? description,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final ServiceProductItem item =
          await ApiService.createService(
        name: name,
        price: price,
        type: type,
        category: category,
        badge: badge,
        durationMinutes: durationMinutes,
        description: description,
        image: _selectedImage,
      );

      _items.insert(0, item);

      _selectedImage = null;
    } catch (e) {
      if (kDebugMode) {
        print('addItem error: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // ───────────────── UPDATE ITEM ─────────────────

  Future<ServiceProductItem?> updateItem({
    required String serviceId,
    required String name,
    required double price,
    required String type,
    required String category,
    String? badge,
    int? durationMinutes,
    String? description,
    String? imageUrl,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final updated = await ApiService.updateService(
        serviceId: serviceId,
        name: name,
        price: price,
        type: type,
        category: category,
        badge: badge,
        durationMinutes: durationMinutes,
        description: description,
        image: imageUrl,
      );

      final idx = _items.indexWhere((e) => e.id == serviceId);
      if (idx != -1) {
        _items[idx] = updated;
      }
      return updated;
    } catch (e) {
      if (kDebugMode) {
        print('updateItem error: $e');
      }
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ───────────────── DELETE ITEM ─────────────────

  Future<void> deleteItem(String id, {String? type}) async {
    try {
      if (type != null && (type.toLowerCase() == 'shop' || type.toLowerCase() == 'product')) {
        await ShopService().deleteShopItem(id, type: type);
      } else {
        await ApiService.deleteService(id);
      }

      _items.removeWhere((e) => e.id == id);

      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('deleteItem error: $e');
      }
    }
  }

  // ───────────────── IMAGE PICK ─────────────────

  Future<void> pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (picked != null) {
        _selectedImage = File(picked.path);

        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('pickImage error: $e');
      }
    }
  }

  // ───────────────── NAVIGATION ─────────────────

  void onNavTap(int index) {
    _currentNavIndex = index;

    notifyListeners();
  }

  // ───────────────── ITEM TAP ─────────────────

  void onItemTap(ServiceProductItem item) {
    if (kDebugMode) {
      print('Tapped: ${item.name}');
    }
  }
}