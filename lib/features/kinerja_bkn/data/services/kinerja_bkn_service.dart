import 'package:dio/dio.dart';
import '../../../../core/error/app_exception.dart';
import '../models/kinerja_bkn_models.dart';

/// Akses API kinerja BKN (cermin hanya-baca; input dilakukan di e-Kinerja BKN).
abstract class KinerjaBknService {
  Future<KinerjaBulan> fetchMe(String month);
  Future<void> refreshMe();
  Future<KinerjaBulan> fetchUser(int userId, String month);
  Future<List<KinerjaBawahan>> fetchSubordinates(String month);
  Future<List<KinerjaSkp>> fetchSkp(int year);
}

class ApiKinerjaBknService implements KinerjaBknService {
  ApiKinerjaBknService(this._dio);
  final Dio _dio;

  @override
  Future<KinerjaBulan> fetchMe(String month) => _get(
        '/kinerja-bkn/me',
        {'month': month},
        (d) => KinerjaBulan.fromJson(d as Map<String, dynamic>),
        'Gagal memuat kinerja',
      );

  @override
  Future<KinerjaBulan> fetchUser(int userId, String month) => _get(
        '/kinerja-bkn/users/$userId',
        {'month': month},
        (d) => KinerjaBulan.fromJson(d as Map<String, dynamic>),
        'Gagal memuat kinerja pegawai',
      );

  @override
  Future<List<KinerjaBawahan>> fetchSubordinates(String month) => _get(
        '/kinerja-bkn/subordinates',
        {'month': month},
        (d) => (d as List).map((e) => KinerjaBawahan.fromJson(e as Map<String, dynamic>)).toList(),
        'Gagal memuat kinerja bawahan',
      );

  @override
  Future<List<KinerjaSkp>> fetchSkp(int year) => _get(
        '/kinerja-bkn/me/skp',
        {'tahun': year},
        (d) => (d as List).map((e) => KinerjaSkp.fromJson(e as Map<String, dynamic>)).toList(),
        'Gagal memuat SKP',
      );

  @override
  Future<void> refreshMe() async {
    try {
      await _dio.post<dynamic>('/kinerja-bkn/me/refresh');
    } on DioException catch (e) {
      throw _map(e, 'Gagal menarik data dari BKN');
    }
  }

  Future<T> _get<T>(
    String path,
    Map<String, dynamic> query,
    T Function(dynamic data) parse,
    String fallback,
  ) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(path, queryParameters: query);
      return parse(res.data!['data']);
    } on DioException catch (e) {
      throw _map(e, fallback);
    }
  }

  Exception _map(DioException e, String fallback) {
    final err = e.error;
    if (err is ApiException) return err;
    if (err is NetworkException) return err;

    final data = e.response?.data;
    final msg = data is Map<String, dynamic> ? data['message'] as String? : null;
    return ApiException(
      statusCode: e.response?.statusCode ?? 0,
      message: msg ?? e.message ?? fallback,
    );
  }
}
