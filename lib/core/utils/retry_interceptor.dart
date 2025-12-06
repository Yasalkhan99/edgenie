import 'package:dio/dio.dart';

/// Retry interceptor for Dio HTTP client
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final Function(String) logPrint;
  final int retries;
  final List<Duration> retryDelays;

  RetryInterceptor({
    required this.dio,
    required this.logPrint,
    this.retries = 3,
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 3),
    ],
  });

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    var extra = err.requestOptions.extra;
    var retriesLeft = (extra['dio_retries'] as int?) ?? retries;

    if (retriesLeft > 0 && _shouldRetry(err)) {
      logPrint('⚠️ Request failed, retrying... ($retriesLeft retries left)');

      // Wait before retrying
      final delayIndex = (retries - retriesLeft) as int;
      final delay = delayIndex < retryDelays.length
          ? retryDelays[delayIndex]
          : retryDelays.last;
      await Future.delayed(delay);

      // Update retry count
      err.requestOptions.extra['dio_retries'] = retriesLeft - 1;

      try {
        // Retry the request
        final response = await dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } catch (e) {
        // If retry fails, continue with error
        return super.onError(err, handler);
      }
    }

    return super.onError(err, handler);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.response?.statusCode != null && 
         err.response!.statusCode! >= 500);
  }
}

