import 'package:intl/intl.dart';

/// Model TPP sesuai Perbup Barru 2026 (sumber kinerja: e-Kinerja BKN).
int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
double _dbl(dynamic v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

String formatRupiah(num v) =>
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(v);

/// Ringkasan ringan (dasbor `current_tpp` dan statistik `tpp`).
class TppSummary {
  const TppSummary({
    required this.year,
    required this.month,
    required this.status,
    required this.statusLabel,
    required this.isProvisional,
    required this.isFinal,
    required this.pagu,
    required this.batasKena,
    required this.nilaiDisiplin,
    required this.nilaiKinerja,
    required this.bruto,
    required this.pph,
    required this.iuran,
    required this.netto,
    required this.nettoDibayar,
    required this.hke,
    required this.hp,
    required this.capaianKinerjaPct,
    required this.potonganDisiplinPct,
  });

  final int year;
  final int month;
  final String status;
  final String statusLabel;
  final bool isProvisional;
  final bool isFinal;
  final int pagu;
  final int batasKena;
  final int nilaiDisiplin;
  final int nilaiKinerja;
  final int bruto;
  final int pph;
  final int iuran;
  final int netto;
  final int nettoDibayar;
  final int hke;
  final int hp;
  final double capaianKinerjaPct;
  final double potonganDisiplinPct;

  factory TppSummary.fromJson(Map<String, dynamic> j) => TppSummary(
        year: _int(j['year']),
        month: _int(j['month']),
        status: (j['status'] as String?) ?? 'data_tidak_lengkap',
        statusLabel: (j['status_label'] as String?) ?? '-',
        isProvisional: j['is_provisional'] as bool? ?? true,
        isFinal: j['is_final'] as bool? ?? false,
        pagu: _int(j['pagu']),
        batasKena: _int(j['batas_kena']),
        nilaiDisiplin: _int(j['nilai_disiplin']),
        nilaiKinerja: _int(j['nilai_kinerja']),
        bruto: _int(j['bruto']),
        pph: _int(j['pph']),
        iuran: _int(j['iuran']),
        netto: _int(j['netto']),
        nettoDibayar: _int(j['netto_dibayar']),
        hke: _int(j['hke']),
        hp: _int(j['hp']),
        capaianKinerjaPct: _dbl(j['capaian_kinerja_pct']),
        potonganDisiplinPct: _dbl(j['potongan_disiplin_pct']),
      );
}

class TppDisiplin {
  const TppDisiplin({
    required this.potonganPct,
    required this.porsi,
    required this.nilai,
    required this.hk,
    required this.hariAlpa,
    required this.hariTl,
    required this.hariPsw,
    required this.hariCuti,
  });

  final double potonganPct;
  final int porsi;
  final int nilai;
  final int hk;
  final int hariAlpa;
  final int hariTl;
  final int hariPsw;
  final int hariCuti;

  factory TppDisiplin.fromJson(Map<String, dynamic> j) => TppDisiplin(
        potonganPct: _dbl(j['potongan_pct']),
        porsi: _int(j['porsi']),
        nilai: _int(j['nilai']),
        hk: _int(j['hk']),
        hariAlpa: _int(j['hari_alpa']),
        hariTl: _int(j['hari_tl']),
        hariPsw: _int(j['hari_psw']),
        hariCuti: _int(j['hari_cuti']),
      );
}

class TppKinerja {
  const TppKinerja({
    required this.capaianPct,
    required this.porsi,
    required this.nilai,
    required this.hke,
    required this.hp,
  });

  final double capaianPct;
  final int porsi;
  final int nilai;
  final int hke;
  final int hp;

  factory TppKinerja.fromJson(Map<String, dynamic> j) => TppKinerja(
        capaianPct: _dbl(j['capaian_pct']),
        porsi: _int(j['porsi']),
        nilai: _int(j['nilai']),
        hke: _int(j['hke']),
        hp: _int(j['hp']),
      );
}

class TppKomponen {
  const TppKomponen({required this.label, required this.nilai, required this.kenaCapaian, this.nomorSk});
  final String label;
  final int nilai;
  final bool kenaCapaian;
  final String? nomorSk;

  factory TppKomponen.fromJson(Map<String, dynamic> j) => TppKomponen(
        label: (j['label'] as String?) ?? (j['jenis'] as String?) ?? '-',
        nilai: _int(j['nilai']),
        kenaCapaian: j['kena_capaian'] as bool? ?? true,
        nomorSk: j['nomor_sk'] as String?,
      );
}

class TppDailyRecord {
  const TppDailyRecord({
    required this.tanggal,
    required this.isHk,
    required this.isHke,
    this.dayStatus,
    required this.lateMinutes,
    required this.earlyMinutes,
    required this.missingIn,
    required this.missingOut,
    required this.potonganPct,
    required this.kinerjaCount,
    required this.kinerjaValid,
  });

  final String tanggal;
  final bool isHk;
  final bool isHke;
  final String? dayStatus;
  final int lateMinutes;
  final int earlyMinutes;
  final bool missingIn;
  final bool missingOut;
  final double potonganPct;
  final int kinerjaCount;
  final bool kinerjaValid;

  factory TppDailyRecord.fromJson(Map<String, dynamic> j) {
    final t = (j['tanggal'] as String?) ?? '';
    return TppDailyRecord(
      tanggal: t.length >= 10 ? t.substring(0, 10) : t,
      isHk: j['is_hk'] as bool? ?? false,
      isHke: j['is_hke'] as bool? ?? false,
      dayStatus: j['day_status'] as String?,
      lateMinutes: _int(j['late_minutes']),
      earlyMinutes: _int(j['early_minutes']),
      missingIn: j['missing_in'] as bool? ?? false,
      missingOut: j['missing_out'] as bool? ?? false,
      potonganPct: _dbl(j['potongan_pct']),
      kinerjaCount: _int(j['kinerja_count']),
      kinerjaValid: j['kinerja_valid'] as bool? ?? false,
    );
  }
}

/// Rincian lengkap `GET /mobile/tpp/my`.
class TppDetailModel {
  const TppDetailModel({
    required this.summary,
    required this.nama,
    required this.nip,
    this.jabatan,
    this.opd,
    this.kelasJabatan,
    this.statusAlasan,
    required this.pj,
    required this.komponenTotal,
    required this.batas,
    required this.prorataFactor,
    required this.disiplin,
    required this.kinerja,
    required this.components,
    required this.dailyRecords,
    required this.warnings,
  });

  final TppSummary summary;
  final String nama;
  final String nip;
  final String? jabatan;
  final String? opd;
  final int? kelasJabatan;
  final String? statusAlasan;
  final int pj;
  final int komponenTotal;
  final int batas;
  final double prorataFactor;
  final TppDisiplin disiplin;
  final TppKinerja kinerja;
  final List<TppKomponen> components;
  final List<TppDailyRecord> dailyRecords;
  final List<String> warnings;

  factory TppDetailModel.fromJson(Map<String, dynamic> j) {
    final period = (j['period'] as Map<String, dynamic>?) ?? const {};
    final disiplinJson = (j['disiplin'] as Map<String, dynamic>?) ?? const {};
    final kinerjaJson = (j['kinerja'] as Map<String, dynamic>?) ?? const {};
    final merged = <String, dynamic>{
      'year': period['year'],
      'month': period['month'],
      'status': j['status'],
      'status_label': j['status_label'],
      'is_provisional': j['is_provisional'],
      'is_final': j['is_final'],
      'pagu': j['pagu'],
      'batas_kena': j['batas_kena'],
      'nilai_disiplin': disiplinJson['nilai'],
      'nilai_kinerja': kinerjaJson['nilai'],
      'bruto': j['bruto'],
      'pph': j['pph'],
      'iuran': j['iuran'],
      'netto': j['netto'],
      'netto_dibayar': j['netto_dibayar'],
      'hke': kinerjaJson['hke'],
      'hp': kinerjaJson['hp'],
      'capaian_kinerja_pct': kinerjaJson['capaian_pct'],
      'potongan_disiplin_pct': disiplinJson['potongan_pct'],
    };
    return TppDetailModel(
      summary: TppSummary.fromJson(merged),
      nama: (j['nama'] as String?) ?? '-',
      nip: (j['nip'] as String?) ?? '-',
      jabatan: j['job_title_name'] as String?,
      opd: j['institution_name'] as String?,
      kelasJabatan: j['kelas_jabatan'] == null ? null : _int(j['kelas_jabatan']),
      statusAlasan: j['status_alasan'] as String?,
      pj: _int(j['pj']),
      komponenTotal: _int(j['komponen_total']),
      batas: _int(j['batas']),
      prorataFactor: _dbl(j['prorata_factor']),
      disiplin: TppDisiplin.fromJson(disiplinJson),
      kinerja: TppKinerja.fromJson(kinerjaJson),
      components: ((j['components'] as List?) ?? [])
          .map((e) => TppKomponen.fromJson(e as Map<String, dynamic>))
          .toList(),
      dailyRecords: ((j['daily_records'] as List?) ?? [])
          .map((e) => TppDailyRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      warnings: ((j['warnings'] as List?) ?? []).map((e) => '$e').toList(),
    );
  }
}
