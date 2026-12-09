import 'package:dio/dio.dart';
import '../../../../core/error/app_exception.dart';
import '../models/kinerja_bkn_models.dart';

/// Akses API kinerja BKN (cermin hanya-baca; input dilakukan di e-Kinerja BKN).
/// Ringkasan hasil tarik langsung dari BKN (`POST /kinerja-bkn/me/refresh` dengan `date`/`month`).
class KinerjaSyncResult {
  const KinerjaSyncResult({
    required this.dates,
    required this.synced,
    required this.failedDates,
    required this.inserted,
    required this.updated,
    required this.deleted,
    required this.message,
  });

  final int dates;
  final int synced;
  final List<String> failedDates;
  final int inserted;
  final int updated;
  final int deleted;
  final String message;

  bool get allOk => failedDates.isEmpty;
  int get changes => inserted + updated + deleted;

  factory KinerjaSyncResult.fromJson(Map<String, dynamic> j) {
    final d = (j['data'] as Map<String, dynamic>?) ?? const {};
    int n(Object? v) => v is num ? v.toInt() : 0;
    return KinerjaSyncResult(
      dates: n(d['dates']),
      synced: n(d['synced']),
      failedDates: ((d['failed_dates'] as List?) ?? const []).map((e) => e.toString()).toList(),
      inserted: n(d['inserted']),
      updated: n(d['updated']),
      deleted: n(d['deleted']),
      message: j['message'] as String? ?? '',
    );
  }
}

abstract class KinerjaBknService {
  Future<KinerjaBulan> fetchMe(String month);
  Future<void> refreshMe();

  /// Tarik langsung kinerja sendiri dari BKN: satu tanggal (`yyyy-MM-dd`) atau satu bulan (`yyyy-MM`).
  Future<KinerjaSyncResult> syncMe({String? date, String? month});
  Future<KinerjaBulan> fetchUser(int userId, String month);
  Future<List<KinerjaBawahan>> fetchSubordinates(String month);
  Future<List<KinerjaSkp>> fetchSkp(int year);

  /// Tarik ulang SKP sendiri dari BKN untuk satu tahun; mengembalikan pesan dari server.
  Future<String> syncSkp(int year);
}

class ApiKinerjaBknService implements KinerjaBknService {
  ApiKinerjaBknService(this._dio);
  final Dio _dio;

  @override
  Future<KinerjaBulan> fetchMe(String month) =>
      _get('/kinerja-bkn/me', {'month': month}, (d) => KinerjaBulan.fromJson(d as Map<String, dynamic>), 'Gagal memuat kinerja');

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

  @override
  Future<KinerjaSyncResult> syncMe({String? date, String? month}) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/kinerja-bkn/me/refresh',
        data: {'date': ?date, 'month': ?month},
        // Satu bulan ±20 dtk di server; beri kelonggaran di atas timeout default 30 dtk.
        options: Options(receiveTimeout: const Duration(seconds: 120)),
      );
      return KinerjaSyncResult.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw _map(e, 'Gagal menarik data dari BKN');
    }
  }

  @override
  Future<String> syncSkp(int year) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/kinerja-bkn/me/skp/refresh',
        queryParameters: {'tahun': year},
        options: Options(receiveTimeout: const Duration(seconds: 120)),
      );
      return (res.data?['message'] as String?) ?? 'SKP berhasil ditarik dari BKN.';
    } on DioException catch (e) {
      throw _map(e, 'Gagal menarik SKP dari BKN');
    }
  }

  Future<T> _get<T>(String path, Map<String, dynamic> query, T Function(dynamic data) parse, String fallback) async {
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
    return ApiException(statusCode: e.response?.statusCode ?? 0, message: msg ?? e.message ?? fallback);
  }
}
