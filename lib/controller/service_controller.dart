import 'package:flutter/foundation.dart';
import 'package:salon_app/model/service_model.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/services/shop_service.dart';

class ServicesProductsController extends ChangeNotifier {
  
  // ── State ───────────────────────────────────────────────────────────────────
  List<ServiceProductItem> _allItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  ServiceTypeFilter _selectedTypeFilter = ServiceTypeFilter.all;
  String _selectedCategory = 'All Categories';
  String _searchQuery = '';

  // ── Getters ─────────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ServiceTypeFilter get selectedTypeFilter => _selectedTypeFilter;
  String get selectedCategory => _selectedCategory;
  List<ServiceProductItem> get allItems => List.unmodifiable(_allItems);
  List<ServiceProductItem> get services => _allItems.where((i) => i.type.toLowerCase() == 'service').isEmpty ? _allItems : _allItems.where((i) => i.type.toLowerCase() == 'service').toList();

  /// Dynamic category list built from data (excluding shop items)
  List<String> get categories {
    final Set<String> cats = {'All Categories'};
    for (final item in _allItems.where((i) => i.type.toLowerCase() != 'shop')) {
      cats.add(_capitalise(item.category));
    }
    return cats.toList();
  }

  /// Count helpers for filter chip labels
  int get servicesCount =>
      _allItems.where((i) => i.type.toLowerCase() == 'service').length;
  int get productsCount =>
      _allItems.where((i) => i.type.toLowerCase() == 'product').length;
  int get packagesCount =>
      _allItems.where((i) => i.type.toLowerCase() == 'package').length;
  int get nonShopCount =>
      _allItems.where((i) => i.type.toLowerCase() != 'shop').length;

  String typeFilterLabel(ServiceTypeFilter f) {
    switch (f) {
      case ServiceTypeFilter.all:
        return 'All ($nonShopCount)';
      case ServiceTypeFilter.services:
        return 'Services ($servicesCount)';
      case ServiceTypeFilter.products:
        return 'Products ($productsCount)';
      case ServiceTypeFilter.packages:
        return 'Packages ($packagesCount)';
    }
  }

  /// Filtered + searched list shown in the UI (excludes shop items)
  List<ServiceProductItem> get filteredItems {
    List<ServiceProductItem> result =
        _allItems.where((i) => i.type.toLowerCase() != 'shop').toList();

    // Type filter
    switch (_selectedTypeFilter) {
      case ServiceTypeFilter.services:
        result = result.where((i) => i.type.toLowerCase() == 'service').toList();
        break;
      case ServiceTypeFilter.products:
        result = result.where((i) => i.type.toLowerCase() == 'product').toList();
        break;
      case ServiceTypeFilter.packages:
        result = result.where((i) => i.type.toLowerCase() == 'package').toList();
        break;
      case ServiceTypeFilter.all:
        break;
    }

    // Category filter
    if (_selectedCategory != 'All Categories') {
      result = result
          .where((i) => _capitalise(i.category) == _selectedCategory)
          .toList();
    }

    // Search
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((i) => i.name.toLowerCase().contains(q))
          .toList();
    }

    return result;
  }

  // ── Public Actions ───────────────────────────────────────────────────────────

  void selectTypeFilter(ServiceTypeFilter filter) {
    _selectedTypeFilter = filter;
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void onSearchChanged(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchItems() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final services = await ApiService.getServices();
      List<ServiceProductItem> shopItemsMapped = [];
      try {
        final shopItems = await ShopService().getMyShopItems();
        shopItemsMapped = shopItems.map((s) {
          return ServiceProductItem(
            id: s.id,
            name: s.title,
            type: 'shop',
            category: 'Shop',
            price: s.price,
            isActive: s.isActive,
            owner: s.owner?.id ?? '',
            createdAt: s.createdAt ?? DateTime.now(),
            updatedAt: s.updatedAt ?? DateTime.now(),
            description: s.description,
            imageUrl: s.image,
          );
        }).toList();
      } catch (e) {
        if (kDebugMode) {
          print('Fetch shop items error in ServicesProductsController: $e');
        }
      }

      _allItems = [...services, ...shopItemsMapped];

      if (kDebugMode) {
        print('SELECT ITEMS COUNT => ${_allItems.length}');
        for (final item in _allItems) {
          print(
            'ITEM => ${item.name} | '
            'TYPE => ${item.type} | '
            'PRICE => ${item.price}',
          );
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
      if (kDebugMode) {
        print('fetchItems error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a single item (after create API call).
  void addItem(ServiceProductItem item) {
    _allItems = [item, ..._allItems];
    notifyListeners();
  }

  /// Update item in list (after update API call).
  void updateItem(ServiceProductItem item) {
    final idx = _allItems.indexWhere((i) => i.id == item.id);
    if (idx != -1) {
      _allItems[idx] = item;
      notifyListeners();
    } else {
      addItem(item);
    }
  }

  /// Remove item by id (after delete API call).
  void removeItem(String id) {
    _allItems = _allItems.where((i) => i.id != id).toList();
    notifyListeners();
  }

  // ── Private Helpers ──────────────────────────────────────────────────────────

  String _capitalise(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}