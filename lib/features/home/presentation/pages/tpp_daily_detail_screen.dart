import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/molecules/app_empty_state.dart';
import '../../../../design_system/components/molecules/app_error_state.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radius.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_typography.dart';
import '../../data/models/tpp_models.dart';
import '../../data/services/statistik_service.dart';
import '../controllers/tpp_detail_controller.dart';

const _bulan = [
  '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

const _alasan = {
  'p15_1_a': 'Tidak memiliki SKP berstatus persetujuan (Pasal 15 ayat 1 huruf a).',
  'skp_tidak_ada': 'Tidak memiliki SKP berstatus persetujuan (Pasal 15 ayat 1 huruf a).',
  'p15_1_b': 'Diberhentikan sementara atau dinonaktifkan sebagai ASN (Pasal 15 ayat 1 huruf b).',
  'p15_2_a': 'Ditunda: kewajiban LHKPN belum dilaporkan (Pasal 15 ayat 2 huruf a).',
};

/// Rincian TPP bulanan milik sendiri: batas maksimal, disiplin, kinerja BKN, pembayaran, dan rincian harian.
class TppDailyDetailScreen extends StatefulWidget {
  const TppDailyDetailScreen({super.key, this.initialMonth, this.initialYear});

  final int? initialMonth;
  final int? initialYear;

  @override
  State<TppDailyDetailScreen> createState() => _TppDailyDetailScreenState();
}

class _TppDailyDetailScreenState extends State<TppDailyDetailScreen> {
  late final TppDetailController c;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<TppDetailController>()) Get.delete<TppDetailController>();
    c = Get.put(TppDetailController(
      service: Get.find<StatistikService>(),
      initialMonth: widget.initialMonth,
      initialYear: widget.initialYear,
    ));
  }

  @override
  void dispose() {
    Get.delete<TppDetailController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Detail TPP', style: typography.titleMedium.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colors.surface,
        elevation: 0,
      ),
      body: Column(children: [
        _monthBar(typography),
        Expanded(
          child: Obx(() {
            if (c.isLoading.value) return const Center(child: CircularProgressIndicator());
            if (c.errorMessage.value != null) {
              return AppErrorState(message: c.errorMessage.value!, onRetry: c.refreshData);
            }
            final d = c.tppData.value;
            if (d == null) {
              return const AppEmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Belum ada data TPP',
                subtitle: 'TPP bulan ini belum tersedia atau Anda bukan penerima TPP.',
              );
            }
            return RefreshIndicator(
              onRefresh: c.refreshData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(AppSpacing.s16.w, AppSpacing.s8.h, AppSpacing.s16.w, AppSpacing.s32.h),
                children: _content(d, colors, typography),
              ),
            );
          }),
        ),
      ]),
    );
  }

  Widget _monthBar(AppTypography typography) => Obx(() {
        final now = DateTime.now();
        final atMax = c.selectedYear.value == now.year && c.selectedMonth.value == now.month;
        void shift(int delta) {
          final next = DateTime(c.selectedYear.value, c.selectedMonth.value + delta);
          if (next.isAfter(DateTime(now.year, now.month))) return;
          c.loadTpp(month: next.month, year: next.year);
        }

        return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(onPressed: () => shift(-1), icon: const Icon(Icons.chevron_left_rounded)),
          Text('${_bulan[c.selectedMonth.value]} ${c.selectedYear.value}', style: typography.titleMedium),
          IconButton(onPressed: atMax ? null : () => shift(1), icon: const Icon(Icons.chevron_right_rounded)),
        ]);
      });

  List<Widget> _content(TppDetailModel d, AppColors colors, AppTypography t) {
    final s = d.summary;
    final gap = SizedBox(height: AppSpacing.s12.h);
    final statusColor = switch (s.status) {
      'diberikan' => colors.success,
      'ditunda' => colors.warning,
      'tidak_diberikan' => colors.error,
      _ => colors.onSurface.withValues(alpha: 0.5),
    };
    final reason = d.statusAlasan == null ? null : (_alasan[d.statusAlasan] ?? d.statusAlasan);

    return [
      if (!s.isFinal) ...[
        Container(
          padding: EdgeInsets.all(AppSpacing.s12.w),
          decoration: BoxDecoration(
            color: colors.warning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.r8),
            border: Border.all(color: colors.warning.withValues(alpha: 0.4)),
          ),
          child: Text('SEMENTARA — angka dapat berubah sampai periode difinalkan.',
              style: t.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        ),
        gap,
      ],
      AppCard(
        outlined: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(d.nama, style: t.titleSmall.copyWith(fontWeight: FontWeight.bold))),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.r8)),
              child: Text(s.statusLabel, style: t.labelSmall.copyWith(color: statusColor, fontWeight: FontWeight.w700)),
            ),
          ]),
          Text('NIP ${d.nip}${d.kelasJabatan != null ? ' · Kelas ${d.kelasJabatan}' : ''}', style: t.caption),
          if (d.jabatan != null) Text('${d.jabatan}${d.opd != null ? ' · ${d.opd}' : ''}', style: t.caption),
          if (reason != null) ...[
            SizedBox(height: AppSpacing.s8.h),
            Text(reason, style: t.bodySmall.copyWith(color: colors.error)),
          ],
        ]),
      ),
      gap,
      _section('TPP Maksimal Bulan Ini', t, [
        _kv('Besaran jabatan', formatRupiah(d.pj), t),
        _kv('Komponen tambahan', formatRupiah(d.komponenTotal), t),
        if (d.prorataFactor > 0 && d.prorataFactor < 1)
          _kv('Prorata bulan tidak penuh', '${(d.prorataFactor * 100).toStringAsFixed(1)}%', t),
        _kv('Batas maksimal', formatRupiah(d.batas), t, bold: true),
      ]),
      gap,
      _section('Disiplin (bobot 40%)', t, [
        _kv('Hari kerja', '${d.disiplin.hk}', t),
        _kv('Alpa', '${d.disiplin.hariAlpa} hari', t),
        _kv('Terlambat (TL)', '${d.disiplin.hariTl} hari', t),
        _kv('Pulang sebelum waktunya (PSW)', '${d.disiplin.hariPsw} hari', t),
        _kv('Cuti', '${d.disiplin.hariCuti} hari', t),
        _kv('Total potongan', '${d.disiplin.potonganPct.toStringAsFixed(1)}%', t),
        _kv('Nilai disiplin', formatRupiah(d.disiplin.nilai), t, bold: true),
      ]),
      gap,
      _section('Produktivitas Kerja (bobot 60%)', t, [
        _kv('Hari kerja efektif (HKE)', '${d.kinerja.hke}', t),
        _kv('Hari ada kinerja (HP)', '${d.kinerja.hp}', t),
        _kv('Capaian', '${d.kinerja.capaianPct.toStringAsFixed(1)}%', t),
        _kv('Nilai produktivitas', formatRupiah(d.kinerja.nilai), t, bold: true),
        Padding(
          padding: EdgeInsets.only(top: 6.h),
          child: Text('Sumber: e-Kinerja BKN', style: t.caption.copyWith(color: colors.onSurface.withValues(alpha: 0.5))),
        ),
      ]),
      gap,
      _section('Pembayaran', t, [
        _kv('Bruto', formatRupiah(s.bruto), t),
        _kv('PPh 21', '− ${formatRupiah(s.pph)}', t),
        _kv('Iuran', '− ${formatRupiah(s.iuran)}', t),
        _kv('Netto', formatRupiah(s.netto), t),
        _kv('Dibayarkan', formatRupiah(s.nettoDibayar), t, bold: true),
      ]),
      if (d.components.isNotEmpty) ...[
        gap,
        _section('Komponen Tambahan', t, [
          for (final k in d.components)
            _kv('${k.label}${k.nomorSk != null ? '\nSK ${k.nomorSk}' : ''}', formatRupiah(k.nilai), t),
        ]),
      ],
      if (d.warnings.isNotEmpty) ...[
        gap,
        _section('Catatan Perhitungan', t, [
          for (final w in d.warnings)
            Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: Text('• ${w.replaceAll(RegExp(r'[_:]+'), ' ')}', style: t.bodySmall),
            ),
        ]),
      ],
      if (d.dailyRecords.isNotEmpty) ...[
        gap,
        _section('Rincian Harian', t, [
          for (final r in d.dailyRecords.where((r) => r.isHk)) _dailyRow(r, colors, t),
        ]),
      ],
    ];
  }

  Widget _section(String title, AppTypography t, List<Widget> children) => AppCard(
        outlined: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: t.titleSmall.copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: AppSpacing.s8.h),
          ...children,
        ]),
      );

  Widget _kv(String k, String v, AppTypography t, {bool bold = false}) => Padding(
        padding: EdgeInsets.only(bottom: 6.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(k, style: t.bodySmall)),
            SizedBox(width: 8.w),
            Text(v, style: t.bodyMedium.copyWith(fontWeight: bold ? FontWeight.bold : FontWeight.w500)),
          ],
        ),
      );

  Widget _dailyRow(TppDailyRecord r, AppColors colors, AppTypography t) {
    final parts = <String>[
      if (r.lateMinutes > 0) 'TL ${r.lateMinutes} mnt',
      if (r.earlyMinutes > 0) 'PSW ${r.earlyMinutes} mnt',
      if (r.missingIn) 'tanpa absen masuk',
      if (r.missingOut) 'tanpa absen pulang',
      if (r.potonganPct > 0) 'potongan ${r.potonganPct.toStringAsFixed(1)}%',
    ];
    final kinerja = !r.isHke ? '' : (r.kinerjaValid ? 'Kinerja ✓' : 'Kinerja ✗');
    final kColor = r.kinerjaValid ? colors.success : colors.error;
    final date = r.tanggal.length >= 10 ? '${r.tanggal.substring(8, 10)}/${r.tanggal.substring(5, 7)}' : r.tanggal;
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 56.w, child: Text(date, style: t.bodySmall.copyWith(fontWeight: FontWeight.w600))),
        Expanded(child: Text([r.dayStatus ?? '-', ...parts].join(' · '), style: t.caption)),
        Text(kinerja, style: t.caption.copyWith(color: kColor, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
