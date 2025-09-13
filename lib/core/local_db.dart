// ignore_for_file: file_names

import 'dart:io';

import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/models/review.dart';
import 'package:ecommerce/models/user.dart';
import 'package:ecommerce/models/favourite.dart';
import 'package:ecommerce/objectbox.g.dart';
import 'package:objectbox/objectbox.dart';
import 'package:path_provider/path_provider.dart';

class LocalDB {
  /// The Store of this app.
  late final Store store;
  // ignore: prefer_typing_uninitialized_variables
  late final productBox;
  // ignore: prefer_typing_uninitialized_variables
  late final userBox;
  // ignore: prefer_typing_uninitialized_variables
  late final reviewBox;
  // ignore: prefer_typing_uninitialized_variables
  late final favouriteBox;

  LocalDB._create(this.store) {
    // Product operations
    productBox = store.box<Product>();
    userBox = store.box<User>();
    reviewBox = store.box<Review>();
    favouriteBox = store.box<Favourite>();
  }

  static get box => null;

  static Future<LocalDB> create() async {
    try {
      final store = await openStore();
      return LocalDB._create(store);
    } catch (e) {
      await _deleteCacheDir();
    }
    final store = await openStore();
    return LocalDB._create(store);
  }

  static Future<void> _deleteCacheDir() async {
    final cacheDir = await getTemporaryDirectory();
    if (cacheDir.existsSync()) {
      cacheDir.deleteSync(recursive: true);
    }
    final appDir = await getApplicationSupportDirectory();
    if (appDir.existsSync()) {
      appDir.deleteSync(recursive: true);
    }
    Directory docDir = await getApplicationDocumentsDirectory();
    if (docDir.existsSync()) {
      docDir.deleteSync(recursive: true);
    }
  }

  // Save products to local database
  Future<void> saveProducts(List<Product> products) async {
    print('DatabaseService: Saving ${products.length} products to database');
    productBox.putMany(products);
    print('DatabaseService: Successfully saved products');
  }

  // Save users to local database
  Future<void> saveUsers(List<User> users) async {
    print('DatabaseService: Saving ${users.length} users to database');
    userBox.putMany(users);
    print('DatabaseService: Successfully saved users');
  }

  // Get all products with pagination
  List<Product> getProducts({int offset = 0, int limit = 20}) {
    final query = productBox.query().build();
    query.offset = offset;
    query.limit = limit;
    final results = query.find();
    query.close();
    return results;
  }

  // Search products by title or body
  List<Product> searchProducts(String searchTerm, {int offset = 0, int limit = 20}) {
    final query = productBox.query(
      Product_.title.contains(searchTerm, caseSensitive: false) |
      Product_.body.contains(searchTerm, caseSensitive: false)
    ).build();
    query.offset = offset;
    query.limit = limit;
    final results = query.find();
    query.close();
    return results;
  }

  // Get products sorted by different criteria
  List<Product> getProductsSorted({
    required String sortBy,
    bool ascending = true,
    int offset = 0,
    int limit = 20,
  }) {
    QueryBuilder<Product> queryBuilder = productBox.query();
    
    switch (sortBy) {
      case 'title':
        queryBuilder = queryBuilder.order(Product_.title, flags: ascending ? 0 : Order.descending);
        break;
      case 'seller':
        queryBuilder = queryBuilder.order(Product_.sellerName, flags: ascending ? 0 : Order.descending);
        break;
      case 'date':
        queryBuilder = queryBuilder.order(Product_.createdAt, flags: ascending ? 0 : Order.descending);
        break;
      default:
        queryBuilder = queryBuilder.order(Product_.id, flags: ascending ? 0 : Order.descending);
    }
    
    final query = queryBuilder.build();
    query.offset = offset;
    query.limit = limit;
    final results = query.find();
    query.close();
    return results;
  }

  // Get products by seller (userId)
  List<Product> getProductsBySeller(int userId, {int offset = 0, int limit = 20}) {
    final query = productBox.query(Product_.userId.equals(userId)).build();
    query.offset = offset;
    query.limit = limit;
    final results = query.find();
    query.close();
    return results;
  }

  // Get user by ID
  User? getUserById(int userId) {
    return userBox.get(userId);
  }

  // Get all users
  List<User> getAllUsers() {
    return userBox.getAll();
  }

  // Get total product count
  int getTotalProductCount() {
    return productBox.count();
  }

  // Get total product count for search
  int getSearchProductCount(String searchTerm) {
    final query = productBox.query(
      Product_.title.contains(searchTerm, caseSensitive: false) |
      Product_.body.contains(searchTerm, caseSensitive: false)
    ).build();
    final count = query.count();
    query.close();
    return count;
  }

  // Clear all data
  Future<void> clearAllData() async {
    productBox.removeAll();
    userBox.removeAll();
    reviewBox.removeAll();
    favouriteBox.removeAll();
  }

  // Reset database (clear and reinitialize)
  Future<void> resetDatabase() async {
    await clearAllData();
    // Force close and reopen store to reset ID sequences
    store.close();
  }

  // Update product with seller name
  Future<void> updateProductWithSellerName(Product product, String sellerName) async {
    product.sellerName = sellerName;
    product.updatedAt = DateTime.now();
    productBox.put(product);
  }

  // Review operations
  Future<void> saveReviews(List<Review> reviews) async {
    reviewBox.putMany(reviews);
  }

  Future<List<Review>> getReviewsForProduct(int productApiId) async {
    final query = reviewBox.query(Review_.postId.equals(productApiId)).build();
    final reviews = query.find();
    query.close();
    return reviews;
  }

  Future<void> addLocalReview(Review review) async {
    reviewBox.put(review);
  }

  // Batch update products with seller names
  Future<void> updateProductsWithSellerNames(Map<int, String> userIdToNameMap) async {
    final products = productBox.getAll();
    for (final product in products) {
      if (userIdToNameMap.containsKey(product.userId)) {
        product.sellerName = userIdToNameMap[product.userId];
        product.updatedAt = DateTime.now();
      }
    }
    productBox.putMany(products);
  }

  // Favourite operations
  Future<void> addToFavourites(int productApiId) async {
    // Check if already exists
    final existingQuery = favouriteBox.query(Favourite_.productApiId.equals(productApiId)).build();
    final existing = existingQuery.findFirst();
    existingQuery.close();
    
    if (existing == null) {
      final favourite = Favourite(productApiId: productApiId);
      favouriteBox.put(favourite);
    }
  }

  Future<void> removeFromFavourites(int productApiId) async {
    final query = favouriteBox.query(Favourite_.productApiId.equals(productApiId)).build();
    final favourite = query.findFirst();
    query.close();
    
    if (favourite != null) {
      favouriteBox.remove(favourite.id);
    }
  }

  bool isFavourite(int productApiId) {
    final query = favouriteBox.query(Favourite_.productApiId.equals(productApiId)).build();
    final favourite = query.findFirst();
    query.close();
    return favourite != null;
  }

  List<int> getAllFavouriteProductIds() {
    final favourites = favouriteBox.getAll();
    return favourites.map((f) => f.productApiId).toList();
  }

  List<Product> getFavouriteProducts() {
    final favouriteIds = getAllFavouriteProductIds();
    if (favouriteIds.isEmpty) return [];
    
    final products = <Product>[];
    for (final apiId in favouriteIds) {
      final query = productBox.query(Product_.apiId.equals(apiId)).build();
      final product = query.findFirst();
      query.close();
      if (product != null) {
        products.add(product);
      }
    }
    return products;
  }

  int getFavouriteCount() {
    return favouriteBox.count();
  }

}
