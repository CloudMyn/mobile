import 'package:flutter_test/flutter_test.dart';
import 'package:presensi/features/kinerja_bkn/data/models/kinerja_bkn_models.dart';

void main() {
  test('PenilaianDetail mem-parse respons laporan penilaian', () {
    final d = PenilaianDetail.fromJson({
      'skp': {
        'id': 'SKP-1',
        'jabatan': 'Analis',
        'atasan': {'nip': '1', 'nama': 'ATASAN FIKTIF'},
      },
      'periode': {
        'id': 'P3',
        'nama': 'Periode Juli 2026 s/d September 2026',
        'tahun': 2026,
        'periode_awal': '2026-07-01',
        'periode_akhir': '2026-09-30',
        'is_final': false,
      },
      'penilaian': {'hasil_kerja': 'sesuai', 'perilaku_kerja': 'sesuai', 'predikat': 'baik'},
      'is_kinerja_harian': true,
      'ringkasan': {'rencana_aksi': 2, 'rencana_aksi_selesai': 1, 'realisasi': 1, 'feedback': 2, 'eviden': 1},
      'rhks': [
        {
          'id': 'R1',
          'rhk': 'Laporan tersusun',
          'jenis': 'utama',
          'rhk_atasan': 'Induk',
          'indikators': [
            {
              'id': 'I1',
              'indikator': 'Jumlah laporan',
              'target': '12 Dokumen',
              'satuan': null,
              'rencana_aksi': [
                {
                  'id': 'A1',
                  'jenis': 'individu',
                  'deskripsi': 'Menyusun',
                  'target': 3,
                  'satuan': 'Laporan',
                  'realisasi': 4,
                  'is_selesai': true,
                  'eviden': 'Lampiran',
                  'bukti_url': 'https://example.test/1',
                },
              ],
              'feedback': [
                {'bagian': 'individu', 'feedback': 'Bagus'},
              ],
            },
          ],
        },
      ],
      'rencana_aksi_lain': [
        {'id': 'A9', 'jenis': 'organisasi', 'deskripsi': 'Lain', 'target': 2, 'satuan': null, 'realisasi': null, 'is_selesai': false},
      ],
      'feedback_lain': [],
      'perilaku': [
        {
          'kode': '1',
          'perilaku': 'Berorientasi Pelayanan',
          'ekspektasi': null,
          'detil': ['a', 'b'],
          'feedback': ['👍'],
        },
      ],
      'eviden': [
        {'label': 'Lampiran', 'url': 'https://example.test/1'},
      ],
      'meta': {'fetched_at': '2026-09-20T10:00:00+08:00', 'stale': true, 'complete': false, 'message': 'BKN down'},
    });

    expect(d.penilaian!.predikat, 'baik');
    expect(d.rhks.single.rhkAtasan, 'Induk');
    final a = d.rhks.single.indikators.single.rencanaAksi.single;
    expect(a.targetLabel, '3 Laporan');
    expect(a.realisasiLabel, '4 Laporan');
    expect(a.isSelesai, isTrue);
    expect(d.rhks.single.indikators.single.feedback, ['Bagus']);
    expect(d.semuaRencanaAksi.length, 2);
    expect(d.perilaku.single.detil, ['a', 'b']);
    expect(d.perilaku.single.feedback, ['👍']);
    expect(d.stale, isTrue);
    expect(d.complete, isFalse);
    expect(d.fetchedAt, isNotNull);
  });

  test('PenilaianItem tanpa predikat', () {
    final i = PenilaianItem.fromJson({
      'periode': {'id': 'P1', 'nama': 'Periode Januari 2026 s/d Maret 2026', 'tahun': 2026},
      'skp': {'id': 'SKP-1', 'jabatan': null},
      'penilaian': null,
      'rincian_diperbarui': null,
    });
    expect(i.penilaian, isNull);
    expect(i.skpId, 'SKP-1');
  });
}
