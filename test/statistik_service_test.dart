import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presensi/features/home/data/services/statistik_service.dart';

class _CapturingAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  Map<String, dynamic> responseBody = {
    'success': true,
    'message': 'OK',
    'data': null,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('StatistikService.fetchMyTpp', () {
    test('mengirim parameter month dalam format Y-m', () async {
      final adapter = _CapturingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      final service = StatistikService(dio);

      final result1 = await service.fetchMyTpp(month: 5, year: 2026);
      expect(result1, isNull);
      expect(adapter.lastOptions?.path, '/mobile/tpp/my');
      expect(adapter.lastOptions?.queryParameters, {'month': '2026-05'});

      final result2 = await service.fetchMyTpp(month: 12, year: 2026);
      expect(result2, isNull);
      expect(adapter.lastOptions?.queryParameters, {'month': '2026-12'});
    });
  });
}
