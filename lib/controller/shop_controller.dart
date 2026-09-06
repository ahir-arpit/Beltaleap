import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:salon_app/model/shop_model.dart';
import 'package:salon_app/services/shop_service.dart';

class ShopController extends ChangeNotifier {
  final ShopService _service = ShopService();

  List<ShopItemModel> _items = [];
  bool _isLoading = false;
  String? _error;

  int _mainTabIndex = 0; // 0 = Explore, 1 = My Shop
  String _selectedCategory = 'All'; // All | Products | Classes | Sessions | Posts

  List<ShopItemModel> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get mainTabIndex => _mainTabIndex;
  String get selectedCategory => _selectedCategory;

  /// Items for current selected main tab
  List<ShopItemModel> get currentTabItems {
    if (_mainTabIndex == 1) {
      return _items.where((i) => i.isMine).toList();
    }
    return _items;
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

  // Counts for category badges
  int get allCount => currentTabItems.length;
  int get productsCount => currentTabItems.where((i) => i.type.toLowerCase() == 'product').length;
  int get classesCount => currentTabItems.where((i) => i.type.toLowerCase() == 'class' || i.type.toLowerCase() == 'workshop').length;
  int get sessionsCount => currentTabItems.where((i) => i.type.toLowerCase() == 'session' || i.type.toLowerCase() == 'event').length;
  int get postsCount => currentTabItems.where((i) => i.type.toLowerCase() == 'post').length;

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
      // Fetch all shop items so category count badges remain full & accurate like web
      _items = await _service.getShopItems(type: 'all');
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setMainTab(int index) {
    if (_mainTabIndex == index) return;
    _mainTabIndex = index;
    notifyListeners();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  Future<bool> addItem(Map<String, dynamic> bodyData) async {
    try {
      final newItem = await _service.createShopItem(bodyData);
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      _items.insert(0, newItem);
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
      final updated = await _service.updateShopItem(id, bodyData);
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      final index = _items.indexWhere((i) => i.id == id);
      if (index != -1) {
        _items[index] = updated;
      }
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
      final item = _items.firstWhere((i) => i.id == id, orElse: () => ShopItemModel(id: id, title: '', type: type ?? 'product'));
      final success = await _service.deleteShopItem(id, type: type ?? item.type);
      if (success) {
        _items.removeWhere((i) => i.id == id);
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
        final index = _items.indexWhere((i) => i.id == id);
        if (index != -1) {
          final old = _items[index];
          _items[index] = ShopItemModel(
            id: old.id,
            title: old.title,
            description: old.description,
            type: old.type,
            price: old.price,
            image: old.image,
            stock: old.stock,
            date: old.date,
            time: old.time,
            duration: old.duration,
            capacity: old.capacity,
            tags: old.tags,
            isActive: !old.isActive,
            visibility: old.visibility,
            owner: old.owner,
            ownerName: old.ownerName,
            createdAt: old.createdAt,
          );
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refresh() async => fetchItems();
}
