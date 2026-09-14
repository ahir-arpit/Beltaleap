import 'package:flutter/material.dart';
import 'package:salon_app/model/shop_model.dart';
import 'package:salon_app/services/shop_service.dart';

class ShopController extends ChangeNotifier {
  final ShopService _service = ShopService();

  List<ShopItemModel> _exploreItems = [];
  List<ShopItemModel> _exploreAllItems = [];
  List<ShopItemModel> _myShopItems = [];
  bool _isLoading = false;
  String? _error;

  int _mainTabIndex = 0; // 0 = Explore, 1 = My Shop
  String _selectedCategory = 'All'; // All | Products | Classes | Sessions | Posts

  List<ShopItemModel> get items => currentTabItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get mainTabIndex => _mainTabIndex;
  String get selectedCategory => _selectedCategory;

  /// Items for current selected main tab
  List<ShopItemModel> get currentTabItems {
    if (_mainTabIndex == 1) {
      return _myShopItems;
    }
    return _exploreItems;
  }

  /// Computed list filtered by main tab and selected category
  List<ShopItemModel> get filteredItems {
    List<ShopItemModel> list = currentTabItems;

    // Filter by category
    final cat = _selectedCategory.toLowerCase();
    if (cat.contains('product')) {
      list = list.where((i) => i.type.toLowerCase() == 'product').toList();
    } else if (cat.contains('class')) {
      list = list.where((i) => i.type.toLowerCase() == 'class' || i.type.toLowerCase() == 'workshop').toList();
    } else if (cat.contains('session')) {
      list = list.where((i) => i.type.toLowerCase() == 'session' || i.type.toLowerCase() == 'event').toList();
    } else if (cat.contains('post')) {
      list = list.where((i) => i.type.toLowerCase() == 'post').toList();
    }

    return list;
  }

  // Source list for counting category badges
  List<ShopItemModel> get _badgeSourceList {
    if (_mainTabIndex == 1) {
      return _myShopItems;
    }
    return _exploreAllItems.isNotEmpty ? _exploreAllItems : _exploreItems;
  }

  int get allCount => _badgeSourceList.length;
  int get productsCount => _badgeSourceList.where((i) => i.type.toLowerCase() == 'product').length;
  int get classesCount => _badgeSourceList.where((i) => i.type.toLowerCase() == 'class' || i.type.toLowerCase() == 'workshop').length;
  int get sessionsCount => _badgeSourceList.where((i) => i.type.toLowerCase() == 'session' || i.type.toLowerCase() == 'event').length;
  int get postsCount => _badgeSourceList.where((i) => i.type.toLowerCase() == 'post').length;

  String getApiTypeForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'products':
      case 'product':
        return 'product';
      case 'classes':
      case 'class':
        return 'class';
      case 'sessions':
      case 'session':
        return 'session';
      case 'posts':
      case 'post':
        return 'post';
      default:
        return 'all';
    }
  }

  Future<void> fetchItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_mainTabIndex == 0) {
        // Explore Tab: GET /api/shop/explore/all?type=...
        final apiType = getApiTypeForCategory(_selectedCategory);
        final fetched = await _service.getExploreItems(type: apiType);
        _exploreItems = fetched;
        if (apiType == 'all' || _exploreAllItems.isEmpty) {
          _exploreAllItems = fetched;
        }
      } else {
        // My Shop Tab: GET /api/shop
        _myShopItems = await _service.getMyShopItems();
      }
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      print('SHOP CONTROLLER FETCH ERROR => $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setMainTab(int index) {
    if (_mainTabIndex == index) return;
    _mainTabIndex = index;
    notifyListeners();
    fetchItems();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
    if (_mainTabIndex == 0) {
      fetchItems();
    }
  }

  Future<bool> addItem(Map<String, dynamic> bodyData) async {
    try {
      final newItem = await _service.createShopItem(bodyData);
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      _myShopItems.insert(0, newItem);
      _exploreItems.insert(0, newItem);
      await fetchItems();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> updateItem(String id, Map<String, dynamic> bodyData) async {
    try {
      await _service.updateShopItem(id, bodyData);
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      await fetchItems();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> deleteItem(String id, {String? type}) async {
    try {
      final currentList = currentTabItems;
      final item = currentList.firstWhere(
        (i) => i.id == id,
        orElse: () => ShopItemModel(id: id, title: '', type: type ?? 'product'),
      );
      final success = await _service.deleteShopItem(id, type: type ?? item.type);
      if (success) {
        _exploreItems.removeWhere((i) => i.id == id);
        _exploreAllItems.removeWhere((i) => i.id == id);
        _myShopItems.removeWhere((i) => i.id == id);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> toggleStatus(String id) async {
    try {
      final success = await _service.toggleShopItemStatus(id);
      if (success) {
        await fetchItems();
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> toggleVisibility(String id) async {
    try {
      final currentList = currentTabItems;
      final index = currentList.indexWhere((i) => i.id == id);
      if (index != -1) {
        final old = currentList[index];
        final newVisibility = old.visibility.toLowerCase() == 'private' ? 'public' : 'private';
        await _service.updateShopItem(id, {
          'title': old.title,
          'description': old.description ?? '',
          'type': old.type,
          'price': old.price,
          'stock': old.stock,
          'isActive': old.isActive,
          'visibility': newVisibility,
        });
        await fetchItems();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refresh() async => fetchItems();
}
