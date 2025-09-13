import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:ecommerce/providers/product_provider.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/models/user.dart';
import 'package:ecommerce/services/api_service.dart';

@GenerateMocks([ApiService])
void main() {
  group('ProductProvider Tests', () {
    late ProductProvider productProvider;

    setUp(() {
      productProvider = ProductProvider();
    });

    test('initial state should be correct', () {
      expect(productProvider.products, isEmpty);
      expect(productProvider.loadingState, LoadingState.idle);
      expect(productProvider.hasMoreData, true);
      expect(productProvider.searchQuery, isEmpty);
    });

    test('searchProducts should update search query and filter products', () {
      // Arrange
      const searchTerm = 'test';
      
      // Act
      productProvider.searchProducts(searchTerm);
      
      // Assert
      expect(productProvider.searchQuery, searchTerm);
    });

    test('sortProducts should update sort option', () {
      // Act
      productProvider.sortProducts(SortOption.title, ascending: false);
      
      // Assert
      expect(productProvider.sortOption, SortOption.title);
      expect(productProvider.sortAscending, false);
    });

    test('clearFilters should reset all filters', () {
      // Arrange
      productProvider.searchProducts('test');
      productProvider.filterBySeller(1);
      
      // Act
      productProvider.clearFilters();
      
      // Assert
      expect(productProvider.searchQuery, isEmpty);
      expect(productProvider.selectedSellerId, isNull);
    });

    test('getSellerName should return correct seller name', () {
      // Arrange
      final user = User(
        apiId: 1,
        name: 'John Doe',
        username: 'johndoe',
        email: 'john@example.com',
      );
      productProvider.users = [user];
      
      // Act
      final sellerName = productProvider.getSellerName(1);
      
      // Assert
      expect(sellerName, 'John Doe');
    });

    test('getSellerName should return Unknown Seller for non-existent user', () {
      // Act
      final sellerName = productProvider.getSellerName(999);
      
      // Assert
      expect(sellerName, 'Unknown Seller');
    });
  });
}
