import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce/providers/favourite_provider.dart';
import 'package:ecommerce/models/product.dart';

void main() {
  group('FavouriteProvider Tests', () {
    late FavouriteProvider favouriteProvider;
    late Product testProduct;

    setUp(() {
      favouriteProvider = FavouriteProvider();
      testProduct = Product(
        apiId: 1,
        userId: 1,
        title: 'Test Product',
        body: 'Test Description',
      );
    });

    test('initial state should be correct', () {
      expect(favouriteProvider.favouriteProducts, isEmpty);
      expect(favouriteProvider.favouriteProductIds, isEmpty);
      expect(favouriteProvider.favouriteCount, 0);
    });

    test('isFavourite should return false for non-favourite product', () {
      expect(favouriteProvider.isFavourite(testProduct.apiId), false);
    });

    test('searchFavourites should return empty list when no favourites', () {
      final result = favouriteProvider.searchFavourites('test');
      expect(result, isEmpty);
    });

    test('searchFavourites should filter favourites by title', () {
      // Arrange
      favouriteProvider.favouriteProducts.add(testProduct);
      
      // Act
      final result = favouriteProvider.searchFavourites('Test');
      
      // Assert
      expect(result.length, 1);
      expect(result[0].title, 'Test Product');
    });

    test('getFavouritesSorted should sort by title ascending', () {
      // Arrange
      final product1 = Product(apiId: 1, userId: 1, title: 'B Product', body: 'Description');
      final product2 = Product(apiId: 2, userId: 1, title: 'A Product', body: 'Description');
      favouriteProvider.favouriteProducts.addAll([product1, product2]);
      
      // Act
      final result = favouriteProvider.getFavouritesSorted(
        sortBy: 'title',
        ascending: true,
      );
      
      // Assert
      expect(result[0].title, 'A Product');
      expect(result[1].title, 'B Product');
    });

    test('getFavouritesSorted should sort by title descending', () {
      // Arrange
      final product1 = Product(apiId: 1, userId: 1, title: 'A Product', body: 'Description');
      final product2 = Product(apiId: 2, userId: 1, title: 'B Product', body: 'Description');
      favouriteProvider.favouriteProducts.addAll([product1, product2]);
      
      // Act
      final result = favouriteProvider.getFavouritesSorted(
        sortBy: 'title',
        ascending: false,
      );
      
      // Assert
      expect(result[0].title, 'B Product');
      expect(result[1].title, 'A Product');
    });
  });
}
