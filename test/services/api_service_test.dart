import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:http/http.dart' as http;
import 'package:ecommerce/services/api_service.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/models/user.dart';

import 'api_service_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  group('ApiService Tests', () {
    late MockClient mockClient;

    setUp(() {
      mockClient = MockClient();
    });

    group('fetchProducts', () {
      test('returns list of products when API call is successful', () async {
        // Arrange
        const mockResponse = '''[
          {
            "userId": 1,
            "id": 1,
            "title": "Test Product",
            "body": "Test Description"
          }
        ]''';

        when(mockClient.get(
          Uri.parse('https://jsonplaceholder.typicode.com/posts'),
          headers: anyNamed('headers'),
        )).thenAnswer((_) async => http.Response(mockResponse, 200));

        // Act
        final result = await ApiService.fetchProducts();

        // Assert
        expect(result, isA<List<Map<String, dynamic>>>());
        expect(result.length, 1);
        expect(result[0]['title'], 'Test Product');
      });

      test('returns mock data when API call fails', () async {
        // Arrange
        when(mockClient.get(
          Uri.parse('https://jsonplaceholder.typicode.com/posts'),
          headers: anyNamed('headers'),
        )).thenAnswer((_) async => http.Response('Error', 500));

        // Act
        final result = await ApiService.fetchProducts();

        // Assert
        expect(result, isA<List<Map<String, dynamic>>>());
        expect(result.isNotEmpty, true);
      });
    });

    group('fetchUsers', () {
      test('returns list of users when API call is successful', () async {
        // Arrange
        const mockResponse = '''[
          {
            "id": 1,
            "name": "Test User",
            "username": "testuser",
            "email": "test@example.com"
          }
        ]''';

        when(mockClient.get(
          Uri.parse('https://jsonplaceholder.typicode.com/users'),
          headers: anyNamed('headers'),
        )).thenAnswer((_) async => http.Response(mockResponse, 200));

        // Act
        final result = await ApiService.fetchUsers();

        // Assert
        expect(result, isA<List<User>>());
        expect(result.length, 1);
        expect(result[0].name, 'Test User');
      });
    });

    group('fetchComments', () {
      test('returns comments for specific post when API call is successful', () async {
        // Arrange
        const mockResponse = '''[
          {
            "postId": 1,
            "id": 1,
            "name": "Great product!",
            "email": "user@example.com",
            "body": "This is a great product review."
          }
        ]''';

        when(mockClient.get(
          Uri.parse('https://jsonplaceholder.typicode.com/comments?postId=1'),
          headers: anyNamed('headers'),
        )).thenAnswer((_) async => http.Response(mockResponse, 200));

        // Act
        final result = await ApiService.fetchComments(postId: 1);

        // Assert
        expect(result, isA<List<Map<String, dynamic>>>());
        expect(result.length, 1);
        expect(result[0]['postId'], 1);
      });
    });
  });
}
