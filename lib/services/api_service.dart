
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs

import '../models/user.dart';
import 'network_service.dart';

// ignore: avoid_classes_with_only_static_members
class ApiService {
  static final NetworkService _networkService = NetworkService.instance;

  // Initialize network service
  static Future<void> initialize() async {
    await _networkService.initialize();
  }
  
  // Mock data for fallback when API is not accessible
  static final List<Map<String, dynamic>> _mockProducts = [
    {'userId': 1, 'id': 1, 'title': 'sunt aut facere repellat provident occaecati excepturi optio reprehenderit', 'body': 'quia et suscipit\nsuscipit recusandae consequuntur expedita et cum\nreprehenderit molestiae ut ut quas totam\nnostrum rerum est autem sunt rem eveniet architecto'},
    {'userId': 1, 'id': 2, 'title': 'qui est esse', 'body': 'est rerum tempore vitae\nsequi sint nihil reprehenderit dolor beatae ea dolores neque\nfugiat blanditiis voluptate porro vel nihil molestiae ut reiciendis\nqui aperiam non debitis possimus qui neque nisi nulla'},
    {'userId': 1, 'id': 3, 'title': 'ea molestias quasi exercitationem repellat qui ipsa sit aut', 'body': 'et iusto sed quo iure\nvoluptatem occaecati omnis eligendi aut ad\nvoluptatem doloribus vel accusantium quis pariatur\nmolestiae porro eius odio et labore et velit aut'},
    {'userId': 2, 'id': 4, 'title': 'eum et est occaecati', 'body': 'ullam et saepe reiciendis voluptatem adipisci\nsit amet autem assumenda provident rerum culpa\nquis hic commodi nesciunt rem tenetur doloremque ipsam iure\nquis sunt voluptatem rerum illo velit'},
    {'userId': 2, 'id': 5, 'title': 'nesciunt quas odio', 'body': 'repudiandae veniam quaerat sunt sed\nalias aut fugiat sit autem sed est\nvoluptatem omnis possimus esse voluptatibus quis\nest aut tenetur dolor neque'},
    {'userId': 3, 'id': 6, 'title': 'dolorem eum magni eos aperiam quia', 'body': 'ut aspernatur corporis harum nihil quis provident sequi\nmollitia nobis aliquid molestiae\nperspiciatis et ea nemo ab reprehenderit accusantium quas\nvoluptate dolores velit et doloremque molestiae'},
    {'userId': 3, 'id': 7, 'title': 'magnam facilis autem', 'body': 'dolore placeat quibusdam ea quo vitae\nmagni quis enim qui quis quo nemo aut saepe\nquidem repellat excepturi ut quia\nsunt ut sequi eos ea sed quas'},
    {'userId': 4, 'id': 8, 'title': 'dolorem dolore est ipsam', 'body': 'dignissimos aperiam dolorem qui eum\nfacilis quibusdam animi sint suscipit qui sint possimus cum\nquaerat magni maiores excepturi\nipsam ut commodi dolor voluptatum modi aut vitae'},
    {'userId': 4, 'id': 9, 'title': 'nesciunt iure omnis dolorem tempora et accusantium', 'body': 'consectetur animi nesciunt iure dolore\nenim quia ad\nveniam autem ut quam aut nobis\net est aut quod aut provident voluptas autem voluptas'},
    {'userId': 5, 'id': 10, 'title': 'optio molestias id quia eum', 'body': 'quo et expedita modi cum officia vel magni\ndoloribus qui repudiandae\nvero nisi sit\nquos veniam quod sed accusamus veritatis error'},
    {'userId': 6, 'id': 11, 'title': 'et ea vero quia laudantium autem', 'body': 'delectus reiciendis molestiae occaecati non minima eveniet qui voluptatibus\naccusamus in eum beatae sit\nvel qui neque voluptates ut commodi qui incidunt\nut animi commodi'},
    {'userId': 7, 'id': 12, 'title': 'in quibusdam tempore odit est dolorem', 'body': 'itaque id aut magnam\npraesentium quia et ea odit et ea voluptas et\nsapiente quia nihil amet occaecati quia id voluptatem\nincidunt ea est distinctio odio'},
    {'userId': 8, 'id': 13, 'title': 'dolorum ut in voluptas mollitia et saepe quo animi', 'body': 'aut dicta possimus sint mollitia voluptas commodi quo doloremque\niste corrupti reiciendis voluptatem eius rerum\nsit cumque quod eligendi laborum minima\nperferendis recusandae assumenda consectetur porro architecto ipsum ipsam'},
    {'userId': 9, 'id': 14, 'title': 'voluptatem eligendi optio', 'body': 'fuga et accusamus dolorum perferendis illo voluptas\nnon doloremque neque facere\nad qui dolorum molestiae beatae\nsed aut voluptas totam sit illum'},
    {'userId': 10, 'id': 15, 'title': 'eveniet quod temporibus', 'body': 'reprehenderit quos placeat\nvelit minima officia dolores impedit repudiandae molestiae nam\nvoluptas recusandae quis delectus\nofficiis harum fugiat vitae'}
  ];
  
  static final List<Map<String, dynamic>> _mockUsers = [
    {'id': 1, 'name': 'Leanne Graham', 'username': 'Bret', 'email': 'Sincere@april.biz'},
    {'id': 2, 'name': 'Ervin Howell', 'username': 'Antonette', 'email': 'Shanna@melissa.tv'},
    {'id': 3, 'name': 'Clementine Bauch', 'username': 'Samantha', 'email': 'Nathan@yesenia.net'},
    {'id': 4, 'name': 'Patricia Lebsack', 'username': 'Karianne', 'email': 'Julianne.OConner@kory.org'},
    {'id': 5, 'name': 'Chelsey Dietrich', 'username': 'Kamren', 'email': 'Lucio_Hettinger@annie.ca'},
    {'id': 6, 'name': 'Mrs. Dennis Schulist', 'username': 'Leopoldo_Corkery', 'email': 'Karley_Dach@jasper.info'},
    {'id': 7, 'name': 'Kurtis Weissnat', 'username': 'Elwyn.Skiles', 'email': 'Telly.Hoeger@billy.biz'},
    {'id': 8, 'name': 'Nicholas Runolfsdottir V', 'username': 'Maxime_Nienow', 'email': 'Sherwood@rosamond.me'},
    {'id': 9, 'name': 'Glenna Reichert', 'username': 'Delphine', 'email': 'Chaim_McDermott@dana.io'},
    {'id': 10, 'name': 'Clementina DuBuque', 'username': 'Moriah.Stanton', 'email': 'Rey.Padberg@karina.biz'}
  ];
  
  // Fetch products from JSONPlaceholder with caching
  static Future<ApiResponse<List<Map<String, dynamic>>>> fetchProducts() async {
    try {
      final response = await _networkService.get<List<dynamic>>('/posts');
      
      if (response.isSuccess && response.data != null) {
        final products = response.data!.cast<Map<String, dynamic>>();
        return ApiResponse.success(products);
      } else {
        // Return mock data if API fails
        return ApiResponse.success(_getMockProducts());
      }
    } catch (e) {
      // Return mock data if network error
      return ApiResponse.success(_getMockProducts());
    }
  }

  // Get mock products
  static List<Map<String, dynamic>> _getMockProducts() {
    return _mockProducts;
  }
  
  // Fetch users from JSONPlaceholder with caching
  static Future<ApiResponse<List<User>>> fetchUsers() async {
    try {
      final response = await _networkService.get<List<dynamic>>('/users');
      
      if (response.isSuccess && response.data != null) {
        final users = response.data!.map((json) => User.fromJson(json)).toList();
        return ApiResponse.success(users);
      } else {
        // Return mock users if API fails
        return ApiResponse.success(_getMockUsers());
      }
    } catch (e) {
      // Return mock users if network error
      return ApiResponse.success(_getMockUsers());
    }
  }

  // Get mock users
  static List<User> _getMockUsers() {
    return _mockUsers.map((json) => User.fromJson(json)).toList();
  }
  
  // Fetch user by ID with caching
  static Future<ApiResponse<User?>> fetchUserById(int userId) async {
    try {
      final response = await _networkService.get<Map<String, dynamic>>('/users/$userId');
      
      if (response.isSuccess && response.data != null) {
        final user = User.fromJson(response.data!);
        return ApiResponse.success(user);
      } else {
        return ApiResponse.success(null);
      }
    } catch (e) {
      return ApiResponse.error('Failed to fetch user: $e');
    }
  }

  // Fetch comments (reviews) from JSONPlaceholder with caching
  static Future<ApiResponse<List<Map<String, dynamic>>>> fetchComments({int? postId}) async {
    try {
      final queryParams = postId != null ? {'postId': postId.toString()} : null;
      final response = await _networkService.get<List<dynamic>>('/comments', queryParameters: queryParams);
      
      if (response.isSuccess && response.data != null) {
        final comments = response.data!.cast<Map<String, dynamic>>();
        return ApiResponse.success(comments);
      } else {
        // Return mock comments if API fails
        return ApiResponse.success(_getMockComments(postId));
      }
    } catch (e) {
      // Return mock comments if network error
      return ApiResponse.success(_getMockComments(postId));
    }
  }

  // POST method - Add new review (simulated)
  static Future<ApiResponse<Map<String, dynamic>>> addReview({
    required int postId,
    required String name,
    required String email,
    required String body,
  }) async {
    try {
      final reviewData = {
        'postId': postId,
        'name': name,
        'email': email,
        'body': body,
      };

      final response = await _networkService.post<Map<String, dynamic>>('/comments', data: reviewData);
      
      if (response.isSuccess) {
        return ApiResponse.success({
          'id': DateTime.now().millisecondsSinceEpoch,
          ...reviewData,
          'success': true,
          'message': 'Review added successfully',
        });
      } else {
        return ApiResponse.error(response.error ?? 'Failed to add review');
      }
    } catch (e) {
      return ApiResponse.error('Failed to add review: $e');
    }
  }

  // PUT method - Update review (simulated)
  static Future<ApiResponse<Map<String, dynamic>>> updateReview({
    required int reviewId,
    required String name,
    required String email,
    required String body,
  }) async {
    try {
      final reviewData = {
        'name': name,
        'email': email,
        'body': body,
      };

      final response = await _networkService.put<Map<String, dynamic>>('/comments/$reviewId', data: reviewData);
      
      if (response.isSuccess) {
        return ApiResponse.success({
          'id': reviewId,
          ...reviewData,
          'success': true,
          'message': 'Review updated successfully',
        });
      } else {
        return ApiResponse.error(response.error ?? 'Failed to update review');
      }
    } catch (e) {
      return ApiResponse.error('Failed to update review: $e');
    }
  }

  // DELETE method - Delete review (simulated)
  static Future<ApiResponse<bool>> deleteReview(int reviewId) async {
    try {
      final response = await _networkService.delete<Map<String, dynamic>>('/comments/$reviewId');
      
      if (response.isSuccess) {
        return ApiResponse.success(true);
      } else {
        return ApiResponse.error(response.error ?? 'Failed to delete review');
      }
    } catch (e) {
      return ApiResponse.error('Failed to delete review: $e');
    }
  }

  // Clear API cache
  static Future<void> clearCache() async {
    await _networkService.clearCache();
  }

  // Mock comments for fallback
  static List<Map<String, dynamic>> _getMockComments(int? postId) {
    final allMockComments = [
      {'postId': 1, 'id': 1, 'name': 'Great product!', 'email': 'user1@example.com', 'body': 'I really love this product. It exceeded my expectations and the quality is amazing.'},
      {'postId': 1, 'id': 2, 'name': 'Excellent quality', 'email': 'user2@example.com', 'body': 'The build quality is fantastic and it arrived quickly. Highly recommended!'},
      {'postId': 2, 'id': 3, 'name': 'Good value', 'email': 'user3@example.com', 'body': 'For the price, this is a great deal. Works exactly as described.'},
      {'postId': 2, 'id': 4, 'name': 'Fast shipping', 'email': 'user4@example.com', 'body': 'Ordered yesterday and received today. Product is as advertised.'},
      {'postId': 3, 'id': 5, 'name': 'Satisfied customer', 'email': 'user5@example.com', 'body': 'Very happy with this purchase. The seller was responsive and helpful.'},
    ];
    
    if (postId != null) {
      return allMockComments.where((comment) => comment['postId'] == postId).toList();
    }
    return allMockComments;
  }
}
