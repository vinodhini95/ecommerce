import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:path_provider/path_provider.dart';

class NetworkService {
  static NetworkService? _instance;
  late Dio _dio;
  late CacheStore _cacheStore;

  NetworkService._internal();

  static NetworkService get instance {
    _instance ??= NetworkService._internal();
    return _instance!;
  }

  Future<void> initialize() async {
    // Initialize cache store
    final cacheDir = await getTemporaryDirectory();
    _cacheStore = HiveCacheStore(cacheDir.path);

    // Initialize Dio
    _dio = Dio(BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'Flutter-Ecommerce-App/1.0',
      },
    ));

    // Add cache interceptor
    _dio.interceptors.add(
      DioCacheInterceptor(
        options: CacheOptions(
          store: _cacheStore,
          policy: CachePolicy.request,
          hitCacheOnErrorExcept: [401, 403, 500],
          maxStale: const Duration(days: 7),
          priority: CachePriority.normal,
          cipher: null,
          keyBuilder: CacheOptions.defaultCacheKeyBuilder,
          allowPostMethod: false,
        ),
      ),
    );

    // Add logging interceptor for debugging
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (object) => print('[DIO] $object'),
      ),
    );

    // Add error handling interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          print('[DIO ERROR] ${error.message}');
          handler.next(error);
        },
      ),
    );
  }

  // GET request with caching
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool useCache = true,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options?.copyWith(
          extra: useCache ? {'dio_cache_interceptor_options': CacheOptions(
            policy: CachePolicy.request,
            maxStale: const Duration(hours: 1),
            store: _cacheStore
          )} : null,
        ),
      );

      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('Unexpected error occurred: $e');
    }
  }

  // POST request
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('Unexpected error occurred: $e');
    }
  }

  // PUT request
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('Unexpected error occurred: $e');
    }
  }

  // DELETE request
  Future<ApiResponse<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('Unexpected error occurred: $e');
    }
  }

  // Handle Dio errors with user-friendly messages
  ApiResponse<T> _handleDioError<T>(DioException error) {
    String message;
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        message = 'Connection timeout. Please check your internet connection.';
        break;
      case DioExceptionType.sendTimeout:
        message = 'Request timeout. Please try again.';
        break;
      case DioExceptionType.receiveTimeout:
        message = 'Server response timeout. Please try again.';
        break;
      case DioExceptionType.badResponse:
        message = _getHttpErrorMessage(error.response?.statusCode);
        break;
      case DioExceptionType.cancel:
        message = 'Request was cancelled.';
        break;
      case DioExceptionType.connectionError:
        message = 'No internet connection. Please check your network.';
        break;
      case DioExceptionType.badCertificate:
        message = 'Security certificate error.';
        break;
      case DioExceptionType.unknown:
        message = 'Network error occurred. Please try again.';
        break;
    }

    return ApiResponse.error(message, statusCode: error.response?.statusCode);
  }

  String _getHttpErrorMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Unauthorized access. Please login again.';
      case 403:
        return 'Access forbidden. You don\'t have permission.';
      case 404:
        return 'Resource not found.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Server error. Please try again later.';
      case 502:
        return 'Bad gateway. Server is temporarily unavailable.';
      case 503:
        return 'Service unavailable. Please try again later.';
      default:
        return 'Server error occurred. Please try again.';
    }
  }

  // Clear cache
  Future<void> clearCache() async {
    await _cacheStore.clean();
  }

  // Close connections
  void close() {
    _dio.close();
  }
}

// API Response wrapper class
class ApiResponse<T> {
  final bool isSuccess;
  final T? data;
  final String? error;
  final int? statusCode;

  ApiResponse._({
    required this.isSuccess,
    this.data,
    this.error,
    this.statusCode,
  });

  factory ApiResponse.success(T data) {
    return ApiResponse._(
      isSuccess: true,
      data: data,
    );
  }

  factory ApiResponse.error(String error, {int? statusCode}) {
    return ApiResponse._(
      isSuccess: false,
      error: error,
      statusCode: statusCode,
    );
  }
}

// API Response states for UI
enum ApiState { idle, loading, success, error, empty }

class ApiStateManager<T> {
  ApiState _state = ApiState.idle;
  T? _data;
  String? _error;

  ApiState get state => _state;
  T? get data => _data;
  String? get error => _error;
  bool get isLoading => _state == ApiState.loading;
  bool get hasError => _state == ApiState.error;
  bool get hasData => _state == ApiState.success && _data != null;
  bool get isEmpty => _state == ApiState.empty;

  void setLoading() {
    _state = ApiState.loading;
    _error = null;
  }

  void setSuccess(T data) {
    _state = ApiState.success;
    _data = data;
    _error = null;
  }

  void setError(String error) {
    _state = ApiState.error;
    _error = error;
  }

  void setEmpty() {
    _state = ApiState.empty;
    _data = null;
    _error = null;
  }

  void reset() {
    _state = ApiState.idle;
    _data = null;
    _error = null;
  }
}
