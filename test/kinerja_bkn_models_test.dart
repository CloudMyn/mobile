import 'package:flutter_test/flutter_test.dart';
import 'package:presensi/features/home/data/models/tpp_models.dart';
import 'package:presensi/features/kinerja_bkn/data/models/kinerja_bkn_models.dart';

void main() {
  group('KinerjaBulan', () {
    test('mengurai ringkasan, hari, dan item', () {
      final b = KinerjaBulan.fromJson({
        'summary': {
          'hk': 20,
          'hke': 18,
          'hp': 9,
          'capaian_pct': 50,
          'cutoff_at': '2026-12-10T16:00:00+00:00',
          'last_synced_at': null,
          'nip_matched': true,
          'skp_status': 'disetujui',
        },
        'days': [
          {
            'date': '2026-11-02',
            'is_hk': true,
            'is_hke': true,
            'day_status': 'hadir',
            'counted': true,
            'items': [
              {
                'id': 7,
                'kegiatan': 'Menyusun laporan',
                'realisasi': '2',
                'satuan': 'Dokumen',
                'waktu_mulai': '08:00',
                'waktu_selesai': '10:00',
                'bukti_eviden': 'https://contoh.test/b.pdf',
                'renaksi': {'deskripsi': 'Rencana', 'target': 12, 'satuan': 'Dokumen'},
                'counted': true,
                'late_input': false,
              }
            ],
          },
          {'date': '2026-11-03', 'is_hk': false, 'is_hke': false, 'counted': false, 'items': []},
        ],
      });

      expect(b.summary.hke, 18);
      expect(b.summary.capaianPct, 50.0);
      expect(b.summary.lastSyncedAt, isNull);
      expect(b.summary.cutoffAt, isNotNull);
      expect(b.days, hasLength(2));
      final item = b.days.first.items.single;
      expect(item.realisasiText, '2 Dokumen');
      expect(item.waktuText, '08:00 – 10:00');
      expect(item.renaksi?.target, '12');
      expect(b.days.last.isHk, isFalse);
    });

    test('bawahan dan SKP', () {
      final w = KinerjaBawahan.fromJson({
        'user_id': 3, 'nip': '1', 'name': 'Contoh', 'hke': 10, 'hp': 5,
        'capaian_pct': 50.0, 'item_count': 8, 'last_input_at': null, 'nip_matched': false,
      });
      expect(w.capaianPct, 50.0);
      expect(w.nipMatched, isFalse);

      final s = KinerjaSkp.fromJson({
        'tahun': 2026,
        'atasan': {'nama': 'Atasan Uji'},
        'rhks': [
          {
            'rhk': 'RHK 1',
            'indikators': [
              {'indikator': 'Jumlah dokumen', 'target': 12, 'satuan': 'Dokumen'}
            ]
          }
        ],
      });
      expect(s.atasanNama, 'Atasan Uji');
      expect(s.rhks.single.indikators.single.target, '12');
    });
  });

  group('TppDetailModel', () {
    final json = {
      'nama': 'Pegawai Uji',
      'nip': '199001012020121001',
      'status': 'diberikan',
      'status_label': 'Diberikan',
      'is_provisional': true,
      'is_final': false,
      'period': {'year': 2026, 'month': 11},
      'pj': 5000000,
      'komponen_total': 500000,
      'pagu': 5500000,
      'batas': 5500000,
      'batas_kena': 5500000,
      'prorata_factor': 1,
      'disiplin': {'potongan_pct': 2.5, 'porsi': 2200000, 'nilai': 2145000, 'hk': 20, 'hari_alpa': 0, 'hari_tl': 1, 'hari_psw': 0, 'hari_cuti': 0},
      'kinerja': {'capaian_pct': 50, 'porsi': 3300000, 'nilai': 1650000, 'hke': 18, 'hp': 9},
      'bruto': 3795000,
      'pph': 190000,
      'iuran': 0,
      'netto': 3605000,
      'netto_dibayar': 3605000,
      'components': [
        {'jenis': 'kondisi_kerja', 'label': 'Kondisi kerja', 'nilai': 500000, 'kena_capaian': true, 'nomor_sk': 'SK/1'}
      ],
      'daily_records': [
        {'tanggal': '2026-11-02T00:00:00.000000Z', 'is_hk': true, 'is_hke': true, 'day_status': 'hadir', 'late_minutes': 5, 'kinerja_valid': true, 'kinerja_count': 1}
      ],
      'warnings': ['skp_tidak_ada'],
    };

    test('mengurai rincian dan menurunkan ringkasan', () {
      final d = TppDetailModel.fromJson(json);
      expect(d.summary.year, 2026);
      expect(d.summary.month, 11);
      expect(d.summary.nettoDibayar, 3605000);
      expect(d.summary.capaianKinerjaPct, 50.0);
      expect(d.summary.potonganDisiplinPct, 2.5);
      expect(d.batas, 5500000);
      expect(d.components.single.nomorSk, 'SK/1');
      expect(d.dailyRecords.single.tanggal, '2026-11-02');
      expect(d.dailyRecords.single.lateMinutes, 5);
      expect(d.warnings, ['skp_tidak_ada']);
    });

    test('ringkasan dasbor tidak butuh bidang opsional', () {
      final s = TppSummary.fromJson({'year': 2026, 'month': 11, 'status': 'ditunda', 'status_label': 'Ditunda'});
      expect(s.nettoDibayar, 0);
      expect(s.isFinal, isFalse);
      expect(formatRupiah(1500000), contains('1.500.000'));
    });
  });
}
