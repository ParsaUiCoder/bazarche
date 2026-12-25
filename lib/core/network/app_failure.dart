import 'package:dio/dio.dart';

/// خطای قابل‌نمایش به کاربر. لایه‌ی UI هیچ‌وقت با DioException کار ندارد.
class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  factory AppFailure.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppFailure('پاسخ سرور طول کشید. دوباره تلاش کنید.');
      case DioExceptionType.connectionError:
        return const AppFailure('اتصال اینترنت برقرار نیست.');
      case DioExceptionType.badResponse:
        return AppFailure('خطای سرور (کد ${e.response?.statusCode}).');
      default:
        return const AppFailure('خطای ناشناخته رخ داد.');
    }
  }

  @override
  String toString() => message;
}