import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductViewModel extends ChangeNotifier {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  Set<int> _favorites = {};

  List<Product> get products => _filteredProducts;
  Set<int> get favorites => _favorites;

  ProductViewModel() {
    loadFavorites();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    _products = await ApiService.fetchProducts();
    _filteredProducts = _products;
    notifyListeners();
  }

  void searchProducts(String query) {
    if (query.isEmpty) {
      _filteredProducts = _products;
    } else {
      _filteredProducts = _products
          .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  void toggleFavorite(int productId) {
    if (_favorites.contains(productId)) {
      _favorites.remove(productId);
    } else {
      _favorites.add(productId);
    }
    saveFavorites();
    notifyListeners();
  }

  bool isFavorite(int productId) => _favorites.contains(productId);

  Future<void> saveFavorites() async {
    final box = await Hive.openBox('favoritesBox');
    await box.put('favorites', _favorites.toList());
  }

  Future<void> loadFavorites() async {
    final box = await Hive.openBox('favoritesBox');
    List stored = box.get('favorites', defaultValue: []);
    _favorites = stored.cast<int>().toSet();
    notifyListeners();
  }

  List<Product> getFavoriteProducts() {
    return _products.where((p) => _favorites.contains(p.id)).toList();
  }
}
