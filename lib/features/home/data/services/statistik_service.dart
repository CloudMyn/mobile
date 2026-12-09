import 'package:dio/dio.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_response.dart';
import '../models/statistik_model.dart';
import '../models/tpp_models.dart';

/// Service untuk GET /mobile/statistik dan /mobile/tpp/my
class StatistikService {
  StatistikService(this._dio);

  final Dio _dio;

  Future<StatistikModel> fetchStatistik({
    required int month,
    required int year,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/mobile/statistik',
        queryParameters: {'month': month, 'year': year},
      );
      return ApiResponse.fromJson(
        response.data!,
        (data) => StatistikModel.fromJson(data as Map<String, dynamic>),
      ).data!;
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      if (err is NetworkException) throw err;
      throw ApiException(
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Gagal memuat statistik',
      );
    }
  }

  Future<TppDetailModel?> fetchMyTpp({
    required int month,
    required int year,
  }) async {
    try {
      final monthParam = '$year-${month.toString().padLeft(2, '0')}';
      final response = await _dio.get<Map<String, dynamic>>(
        '/mobile/tpp/my',
        queryParameters: {'month': monthParam},
      );
      return ApiResponse.fromJson(
        response.data!,
        (data) => TppDetailModel.fromJson(data as Map<String, dynamic>),
      ).data;
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      if (err is NetworkException) throw err;
      throw ApiException(
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Gagal memuat rincian TPP',
      );
    }
  }

  Future<List<int>> downloadAttendanceReportPdf({
    required int year,
    required int month,
    String scope = 'monthly',
    String? date,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'year': year,
        'month': month,
        'scope': scope,
      };
      if (date != null && date.isNotEmpty) {
        queryParams['date'] = date;
      }

      final response = await _dio.get<List<int>>(
        '/reports/attendance/my/pdf',
        queryParameters: queryParams,
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? [];
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      if (err is NetworkException) throw err;
      throw ApiException(
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Gagal mengunduh laporan PDF presensi',
      );
    }
  }
}
