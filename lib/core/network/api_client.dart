import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../services/storage_service.dart';

class ApiClient {
  static const String baseUrl = 'https://camfexbe.onrender.com/api/v1/';
  final Dio dio;

  /// Guard flag prevents multiple concurrent 401 handlers from racing
  /// and firing duplicate logouts / snackbars.
  bool _isLoggingOut = false;

  ApiClient() : dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 60),
    sendTimeout: const Duration(seconds: 60),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  )) {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final storage = Get.find<StorageService>();
        if (storage.hasToken) {
          options.headers['Authorization'] = 'Bearer ${storage.getToken()}';
        }
        print('REQUEST[${options.method}] => URI: ${options.uri}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('RESPONSE[${response.statusCode}] => URI: ${response.requestOptions.uri}');
        return handler.next(response);
      },
      onError: (DioException e, handler) async {
        print('ERROR[${e.response?.statusCode}] => URI: ${e.requestOptions.uri}');
        print('ERROR DATA: ${e.response?.data}');

        // ── Hard 401 Boundary ──────────────────────────────
        // Backend has no refresh-token mechanism.
        // On ANY 401: wipe local session, force user to /landing.
        if (e.response?.statusCode == 401 && !_isLoggingOut) {
          _isLoggingOut = true;
          try {
            final storage = Get.find<StorageService>();
            await storage.clearAll();
            Get.offAllNamed('/landing');
            Get.snackbar(
              'Session Expired',
              'Your session has ended. Please log in again.',
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 3),
            );
          } finally {
            // Reset after a short delay so the navigation settles
            Future.delayed(const Duration(seconds: 2), () => _isLoggingOut = false);
          }
        }

        return handler.next(e);
      },
    ));
  }
}
