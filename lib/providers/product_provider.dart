import 'package:ecommerce/main.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/user.dart';
import '../services/api_service.dart';

enum SortOption { title, seller, date }
enum LoadingState { idle, loading, loadingMore, error }

class ProductProvider with ChangeNotifier {
  
  List<Product> _products = [];
  List<User> _users = [];
  LoadingState _loadingState = LoadingState.idle;
  String _errorMessage = '';
  
  // Pagination
  int _currentPage = 0;
  final int _itemsPerPage = 20;
  bool _hasMoreData = true;
  
  // Search and filter
  String _searchQuery = '';
  SortOption _sortOption = SortOption.title;
  bool _sortAscending = true;
  int? _selectedSellerId;
  
  // Getters
  List<Product> get products => _products;
  List<User> get users => _users;
  LoadingState get loadingState => _loadingState;
  String get errorMessage => _errorMessage;
  bool get hasMoreData => _hasMoreData;
  String get searchQuery => _searchQuery;
  SortOption get sortOption => _sortOption;
  bool get sortAscending => _sortAscending;
  int? get selectedSellerId => _selectedSellerId;
  
  // Initialize data
  Future<void> initializeData() async {
    _setLoadingState(LoadingState.loading);
    
    try {
      // Check if we have data in local database
      final localProducts = localDB.getProducts();
      final localUsers = localDB.getAllUsers();
      
      if (localProducts.isNotEmpty && localUsers.isNotEmpty) {
        // Load from local database
        _products = localProducts;
        _users = localUsers;
        _currentPage = 1;
        _hasMoreData = localProducts.length == _itemsPerPage;
        print('ProductProvider: Loaded from local database');
        _setLoadingState(LoadingState.idle);
        return;
      }
      
      // Fetch from API if no local data=
      await _fetchFromAPI();
      
    } catch (e) {
      _setError('Failed to initialize data: $e');
    }
  }
  
  // Fetch data from API
  Future<void> _fetchFromAPI() async {
    try {
      // Fetch users first
      final usersResponse = await ApiService.fetchUsers();
      if (usersResponse.isSuccess && usersResponse.data != null) {
        await localDB.saveUsers(usersResponse.data!);
        _users = usersResponse.data!;
      } else {
        _setError(usersResponse.error ?? 'Failed to fetch users');
        return;
      }
      
      // Create user ID to name mapping using apiId
      final userIdToNameMap = <int, String>{};
      for (final user in users) {
        userIdToNameMap[user.apiId] = user.name;
      }
      
      // Fetch products
      final productsResponse = await ApiService.fetchProducts();
      if (productsResponse.isSuccess && productsResponse.data != null) {
        final products = productsResponse.data!.map((json) => Product.fromJson(json)).toList();
      
      // Update products with seller names
      for (final product in products) {
        product.sellerName = userIdToNameMap[product.userId] ?? 'Unknown Seller';
      }
      
      // Save to local database
      await localDB.saveProducts(products);
      
      // Load first page
      _products = products.take(_itemsPerPage).toList();
      _currentPage = 1;
      _hasMoreData = products.length > _itemsPerPage;
      _setLoadingState(LoadingState.idle);
      } else {
        _setError(productsResponse.error ?? 'Failed to fetch products');
      }
    } catch (e) {
      _setError('Failed to fetch products: $e');
    }
  }
  
  // Load more products (pagination)
  Future<void> loadMoreProducts() async {
    if (_loadingState == LoadingState.loadingMore || !_hasMoreData) return;
    
    _setLoadingState(LoadingState.loadingMore);
    
    try {
      final offset = _currentPage * _itemsPerPage;
      List<Product> newProducts;
      
      if (_searchQuery.isNotEmpty) {
        newProducts = localDB.searchProducts(
          _searchQuery,
          offset: offset,
          limit: _itemsPerPage,
        );
      } else if (_selectedSellerId != null) {
        newProducts = localDB.getProductsBySeller(
          _selectedSellerId!,
          offset: offset,
          limit: _itemsPerPage,
        );
      } else {
        newProducts = localDB.getProductsSorted(
          sortBy: _sortOption.name,
          ascending: _sortAscending,
          offset: offset,
          limit: _itemsPerPage,
        );
      }
      
      if (newProducts.isNotEmpty) {
        _products.addAll(newProducts);
        _currentPage++;
        _hasMoreData = newProducts.length == _itemsPerPage;
      } else {
        _hasMoreData = false;
      }
      
      _setLoadingState(LoadingState.idle);
      
    } catch (e) {
      _setError('Failed to load more products: $e');
    }
  }
  
  // Search products
  Future<void> searchProducts(String query) async {
    _searchQuery = query;
    _selectedSellerId = null;
    await _refreshProducts();
  }
  
  // Filter by seller
  Future<void> filterBySeller(int? sellerId) async {
    _selectedSellerId = sellerId;
    _searchQuery = '';
    await _refreshProducts();
  }
  
  // Sort products
  Future<void> sortProducts(SortOption sortOption, bool ascending) async {
    _sortOption = sortOption;
    _sortAscending = ascending;
    await _refreshProducts();
  }
  
  // Clear filters
  Future<void> clearFilters() async {
    _searchQuery = '';
    _selectedSellerId = null;
    _sortOption = SortOption.title;
    _sortAscending = true;
    await _refreshProducts();
  }
  
  // Refresh products based on current filters
  Future<void> _refreshProducts() async {
    _setLoadingState(LoadingState.loading);
    _currentPage = 0;
    _hasMoreData = true;
    
    try {
      List<Product> newProducts;
      
      if (_searchQuery.isNotEmpty) {
        newProducts = localDB.searchProducts(
          _searchQuery,
          limit: _itemsPerPage,
        );
      } else if (_selectedSellerId != null) {
        newProducts = localDB.getProductsBySeller(
          _selectedSellerId!,
          limit: _itemsPerPage,
        );
      } else {
        newProducts = localDB.getProductsSorted(
          sortBy: _sortOption.name,
          ascending: _sortAscending,
          limit: _itemsPerPage,
        );
      }
      
      _products = newProducts;
      _currentPage = 1;
      _hasMoreData = newProducts.length == _itemsPerPage;
      
      _setLoadingState(LoadingState.idle);
      
    } catch (e) {
      _setError('Failed to refresh products: $e');
    }
  }
  
  // Refresh data from API
  Future<void> refreshFromAPI() async {
    _setLoadingState(LoadingState.loading);
    _currentPage = 0;
    _hasMoreData = true;
    _products.clear();

    await localDB.resetDatabase();
    await _fetchFromAPI();
  }
  
  // Helper methods
  void _setLoadingState(LoadingState state) {
    _loadingState = state;
    notifyListeners();
  }
  
  void _setError(String message) {
    _errorMessage = message;
    _loadingState = LoadingState.error;
    notifyListeners();
  }
  
  // Get seller name by ID
  String getSellerName(int userId) {
    final user = _users.firstWhere(
      (user) => user.apiId == userId,
      orElse: () => User(apiId: 0, name: 'Unknown Seller', username: '', email: ''),
    );
    return user.name;
  }
}
