import 'package:flutter/material.dart';
import '../main.dart';
import '../models/product.dart';

class FavouriteProvider with ChangeNotifier {
  List<Product> _favouriteProducts = [];
  Set<int> _favouriteProductIds = {};

  List<Product> get favouriteProducts => _favouriteProducts;
  Set<int> get favouriteProductIds => _favouriteProductIds;
  int get favouriteCount => _favouriteProducts.length;

  // Initialize favourites from local database
  Future<void> loadFavourites() async {
    try {
      _favouriteProducts = localDB.getFavouriteProducts();
      _favouriteProductIds = localDB.getAllFavouriteProductIds().toSet();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading favourites: $e');
    }
  }

  // Check if a product is favourite
  bool isFavourite(int productApiId) {
    return _favouriteProductIds.contains(productApiId);
  }

  // Toggle favourite status
  Future<void> toggleFavourite(Product product) async {
    try {
      if (isFavourite(product.apiId)) {
        // Remove from favourites
        await localDB.removeFromFavourites(product.apiId);
        _favouriteProducts.removeWhere((p) => p.apiId == product.apiId);
        _favouriteProductIds.remove(product.apiId);
      } else {
        // Add to favourites
        await localDB.addToFavourites(product.apiId);
        _favouriteProducts.add(product);
        _favouriteProductIds.add(product.apiId);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error toggling favourite: $e');
    }
  }

  // Add to favourites
  Future<void> addToFavourites(Product product) async {
    if (!isFavourite(product.apiId)) {
      try {
        await localDB.addToFavourites(product.apiId);
        _favouriteProducts.add(product);
        _favouriteProductIds.add(product.apiId);
        notifyListeners();
      } catch (e) {
        debugPrint('Error adding to favourites: $e');
      }
    }
  }

  // Remove from favourites
  Future<void> removeFromFavourites(Product product) async {
    if (isFavourite(product.apiId)) {
      try {
        await localDB.removeFromFavourites(product.apiId);
        _favouriteProducts.removeWhere((p) => p.apiId == product.apiId);
        _favouriteProductIds.remove(product.apiId);
        notifyListeners();
      } catch (e) {
        debugPrint('Error removing from favourites: $e');
      }
    }
  }

  // Clear all favourites
  Future<void> clearAllFavourites() async {
    try {
      for (final product in List.from(_favouriteProducts)) {
        await localDB.removeFromFavourites(product.apiId);
      }
      _favouriteProducts.clear();
      _favouriteProductIds.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing favourites: $e');
    }
  }

  // Search within favourites
  List<Product> searchFavourites(String query) {
    if (query.isEmpty) return _favouriteProducts;
    
    return _favouriteProducts.where((product) {
      return product.title.toLowerCase().contains(query.toLowerCase()) ||
             product.body.toLowerCase().contains(query.toLowerCase()) ||
             (product.sellerName?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  }

  // Get favourites sorted
  List<Product> getFavouritesSorted({
    required String sortBy,
    bool ascending = true,
  }) {
    final products = List<Product>.from(_favouriteProducts);
    
    switch (sortBy) {
      case 'title':
        products.sort((a, b) => ascending 
          ? a.title.compareTo(b.title)
          : b.title.compareTo(a.title));
        break;
      case 'seller':
        products.sort((a, b) {
          final aName = a.sellerName ?? '';
          final bName = b.sellerName ?? '';
          return ascending 
            ? aName.compareTo(bName)
            : bName.compareTo(aName);
        });
        break;
      case 'date':
        products.sort((a, b) => ascending 
          ? a.createdAt.compareTo(b.createdAt)
          : b.createdAt.compareTo(a.createdAt));
        break;
    }
    
    return products;
  }
}
