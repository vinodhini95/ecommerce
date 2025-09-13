import '../models/product.dart';
import '../models/user.dart';
import '../models/review.dart';
import '../objectbox.g.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static Store? _store;

  DatabaseService._internal();

  static DatabaseService get instance {
    _instance ??= DatabaseService._internal();
    return _instance!;
  }

  static Future<void> initialize() async {
    if (_store == null) {
      _store = await openStore();
    }
  }

  Store get store {
    if (_store == null) {
      throw Exception('Database not initialized. Call DatabaseService.initialize() first.');
    }
    return _store!;
  }

  // Product operations
  late final Box<Product> productBox;
  late final Box<User> userBox;
  late final Box<Review> reviewBox;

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
  }

  // Reset database (clear and reinitialize)
  Future<void> resetDatabase() async {
    await clearAllData();
    // Force close and reopen store to reset ID sequences
    _store?.close();
    _store = null;
    await initialize();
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

  // Close the database
  static void close() {
    _store?.close();
    _store = null;
  }
}
