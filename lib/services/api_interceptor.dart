import 'package:dio/dio.dart';
import 'package:ims/services/auth_service.dart';

class ApiInterceptor extends Interceptor {
  final AuthService authService;

  ApiInterceptor(this.authService);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add token if available
    if (authService.accessToken != null) {
      options.headers['Authorization'] = 'Bearer ${authService.accessToken}';
    }
    
    // Log request for debugging
    print('${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    print('${err.response?.statusCode} ${err.requestOptions.uri}');
    
    // Handle 401 Unauthorized
    if (err.response?.statusCode == 401) {
      final refreshed = await authService.refreshToken();
      if (refreshed) {
        // Retry the original request with new token
        final options = err.requestOptions;
        options.headers['Authorization'] = 'Bearer ${authService.accessToken}';
        
        try {
          final response = await Dio().fetch(options);
          return handler.resolve(response);
        } catch (retryError) {
        }
      } else {
        // Refresh failed, logout user
        await authService.logout();
      }
    }
    
    handler.next(err);
  }
}