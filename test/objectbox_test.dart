import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/models/user.dart';

void main() {
  group('ObjectBox Models', () {
    test('Product.fromJson should create valid product', () {
      final json = {
        'id': 1,
        'userId': 1,
        'title': 'Test Product',
        'body': 'Test Description'
      };
      
      final product = Product.fromJson(json);
      
      expect(product.apiId, equals(1));
      expect(product.userId, equals(1));
      expect(product.title, equals('Test Product'));
      expect(product.body, equals('Test Description'));
      expect(product.id, equals(0)); // ObjectBox ID should be 0 initially
    });
    
    test('User.fromJson should create valid user', () {
      final json = {
        'id': 1,
        'name': 'Test User',
        'username': 'testuser',
        'email': 'test@example.com'
      };
      
      final user = User.fromJson(json);
      
      expect(user.apiId, equals(1));
      expect(user.name, equals('Test User'));
      expect(user.username, equals('testuser'));
      expect(user.email, equals('test@example.com'));
      expect(user.id, equals(0)); // ObjectBox ID should be 0 initially
    });
  });
}
