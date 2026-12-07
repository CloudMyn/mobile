/// Model kinerja harian dari e-Kinerja BKN (hanya baca).
int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
double _dbl(dynamic v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

class KinerjaRenaksi {
  const KinerjaRenaksi({this.deskripsi, this.target, this.satuan});
  final String? deskripsi;
  final String? target;
  final String? satuan;

  factory KinerjaRenaksi.fromJson(Map<String, dynamic> j) => KinerjaRenaksi(
        deskripsi: j['deskripsi'] as String?,
        target: j['target']?.toString(),
        satuan: j['satuan'] as String?,
      );
}

class KinerjaItem {
  const KinerjaItem({
    required this.id,
    required this.kegiatan,
    this.realisasi,
    this.satuan,
    this.waktuMulai,
    this.waktuSelesai,
    this.buktiEviden,
    this.renaksi,
    this.createdAt,
    required this.counted,
    required this.lateInput,
  });

  final int id;
  final String kegiatan;
  final String? realisasi;
  final String? satuan;
  final String? waktuMulai;
  final String? waktuSelesai;
  final String? buktiEviden;
  final KinerjaRenaksi? renaksi;
  final String? createdAt;

  /// Dihitung sebagai kinerja valid (tidak diinput melewati batas cut-off).
  final bool counted;
  final bool lateInput;

  String get realisasiText {
    final r = realisasi;
    if (r == null || r.isEmpty) return '';
    return satuan == null || satuan!.isEmpty ? r : '$r $satuan';
  }

  String get waktuText {
    if (waktuMulai == null) return '';
    return waktuSelesai == null ? waktuMulai! : '$waktuMulai – $waktuSelesai';
  }

  factory KinerjaItem.fromJson(Map<String, dynamic> j) => KinerjaItem(
        id: _int(j['id']),
        kegiatan: (j['kegiatan'] as String?) ?? '-',
        realisasi: j['realisasi']?.toString(),
        satuan: j['satuan'] as String?,
        waktuMulai: j['waktu_mulai'] as String?,
        waktuSelesai: j['waktu_selesai'] as String?,
        buktiEviden: j['bukti_eviden'] as String?,
        renaksi: j['renaksi'] is Map<String, dynamic>
            ? KinerjaRenaksi.fromJson(j['renaksi'] as Map<String, dynamic>)
            : null,
        createdAt: j['created_at'] as String?,
        counted: j['counted'] as bool? ?? true,
        lateInput: j['late_input'] as bool? ?? false,
      );
}

class KinerjaDay {
  const KinerjaDay({
    required this.date,
    required this.isHk,
    required this.isHke,
    this.dayStatus,
    required this.counted,
    required this.items,
  });

  final DateTime date;
  final bool isHk;
  final bool isHke;
  final String? dayStatus;

  /// Hari efektif yang memiliki minimal satu kinerja valid.
  final bool counted;
  final List<KinerjaItem> items;

  factory KinerjaDay.fromJson(Map<String, dynamic> j) => KinerjaDay(
        date: DateTime.parse(j['date'] as String),
        isHk: j['is_hk'] as bool? ?? false,
        isHke: j['is_hke'] as bool? ?? false,
        dayStatus: j['day_status'] as String?,
        counted: j['counted'] as bool? ?? false,
        items: ((j['items'] as List?) ?? [])
            .map((e) => KinerjaItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class KinerjaSummary {
  const KinerjaSummary({
    required this.hk,
    required this.hke,
    required this.hp,
    required this.capaianPct,
    this.cutoffAt,
    this.lastSyncedAt,
    required this.nipMatched,
    this.skpStatus,
  });

  final int hk;
  final int hke;
  final int hp;
  final double capaianPct;
  final DateTime? cutoffAt;
  final DateTime? lastSyncedAt;
  final bool nipMatched;
  final String? skpStatus;

  factory KinerjaSummary.fromJson(Map<String, dynamic> j) => KinerjaSummary(
        hk: _int(j['hk']),
        hke: _int(j['hke']),
        hp: _int(j['hp']),
        capaianPct: _dbl(j['capaian_pct']),
        cutoffAt: DateTime.tryParse('${j['cutoff_at'] ?? ''}')?.toLocal(),
        lastSyncedAt: DateTime.tryParse('${j['last_synced_at'] ?? ''}')?.toLocal(),
        nipMatched: j['nip_matched'] as bool? ?? false,
        skpStatus: j['skp_status']?.toString(),
      );
}

class KinerjaBulan {
  const KinerjaBulan({required this.summary, required this.days});
  final KinerjaSummary summary;
  final List<KinerjaDay> days;

  factory KinerjaBulan.fromJson(Map<String, dynamic> j) => KinerjaBulan(
        summary: KinerjaSummary.fromJson(j['summary'] as Map<String, dynamic>),
        days: ((j['days'] as List?) ?? [])
            .map((e) => KinerjaDay.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class KinerjaBawahan {
  const KinerjaBawahan({
    required this.userId,
    this.nip,
    required this.name,
    required this.hke,
    required this.hp,
    required this.capaianPct,
    required this.itemCount,
    this.lastInputAt,
    required this.nipMatched,
  });

  final int userId;
  final String? nip;
  final String name;
  final int hke;
  final int hp;
  final double capaianPct;
  final int itemCount;
  final DateTime? lastInputAt;
  final bool nipMatched;

  factory KinerjaBawahan.fromJson(Map<String, dynamic> j) => KinerjaBawahan(
        userId: _int(j['user_id']),
        nip: j['nip'] as String?,
        name: (j['name'] as String?) ?? '-',
        hke: _int(j['hke']),
        hp: _int(j['hp']),
        capaianPct: _dbl(j['capaian_pct']),
        itemCount: _int(j['item_count']),
        lastInputAt: DateTime.tryParse('${j['last_input_at'] ?? ''}')?.toLocal(),
        nipMatched: j['nip_matched'] as bool? ?? false,
      );
}

class SkpIndikator {
  const SkpIndikator({this.indikator, this.target, this.satuan});
  final String? indikator;
  final String? target;
  final String? satuan;

  factory SkpIndikator.fromJson(Map<String, dynamic> j) => SkpIndikator(
        indikator: j['indikator'] as String?,
        target: j['target']?.toString(),
        satuan: j['satuan'] as String?,
      );
}

class SkpRhk {
  const SkpRhk({this.rhk, this.aspek, required this.indikators});
  final String? rhk;
  final String? aspek;
  final List<SkpIndikator> indikators;

  factory SkpRhk.fromJson(Map<String, dynamic> j) => SkpRhk(
        rhk: j['rhk'] as String?,
        aspek: j['aspek'] as String?,
        indikators: ((j['indikators'] as List?) ?? [])
            .map((e) => SkpIndikator.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class KinerjaSkp {
  const KinerjaSkp({
    required this.tahun,
    this.periodeAwal,
    this.periodeAkhir,
    this.status,
    this.jabatan,
    this.atasanNama,
    required this.rhks,
  });

  final int tahun;
  final String? periodeAwal;
  final String? periodeAkhir;
  final String? status;
  final String? jabatan;
  final String? atasanNama;
  final List<SkpRhk> rhks;

  factory KinerjaSkp.fromJson(Map<String, dynamic> j) => KinerjaSkp(
        tahun: _int(j['tahun']),
        periodeAwal: j['periode_awal'] as String?,
        periodeAkhir: j['periode_akhir'] as String?,
        status: j['status'] as String?,
        jabatan: j['jabatan'] as String?,
        atasanNama: (j['atasan'] is Map) ? (j['atasan'] as Map)['nama'] as String? : null,
        rhks: ((j['rhks'] as List?) ?? [])
            .map((e) => SkpRhk.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
