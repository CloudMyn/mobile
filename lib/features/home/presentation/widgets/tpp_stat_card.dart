import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radius.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_typography.dart';
import '../../data/models/tpp_models.dart';
import '../controllers/statistik_controller.dart';
import '../pages/tpp_daily_detail_screen.dart';

/// Kartu ringkas TPP bulan terpilih pada halaman statistik.
class TppStatCard extends StatelessWidget {
  const TppStatCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<StatistikController>();
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;

    return Obx(() {
      final tpp = ctrl.data.value?.tpp;
      final period = ctrl.data.value?.period;

      if (tpp == null) {
        return AppCard(
          outlined: true,
          child: Row(children: [
            Icon(Icons.account_balance_wallet_rounded, color: colors.primary),
            SizedBox(width: AppSpacing.s12.w),
            Expanded(
              child: Text(
                period != null ? 'Belum ada data TPP untuk ${period.label}' : 'Belum ada data TPP',
                style: typography.bodyMedium.copyWith(color: colors.onSurface.withValues(alpha: 0.7)),
              ),
            ),
          ]),
        );
      }

      final statusColor = switch (tpp.status) {
        'diberikan' => colors.success,
        'ditunda' => colors.warning,
        'tidak_diberikan' => colors.error,
        _ => colors.onSurface.withValues(alpha: 0.5),
      };

      return AppCard(
        outlined: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.r8),
                ),
                child: Icon(Icons.account_balance_wallet_rounded, color: colors.primary, size: 20),
              ),
              SizedBox(width: AppSpacing.s12.w),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Statistik TPP', style: typography.titleSmall.copyWith(fontWeight: FontWeight.bold)),
                  Text(period?.label ?? '${tpp.month}/${tpp.year}',
                      style: typography.caption.copyWith(color: colors.onSurface.withValues(alpha: 0.5))),
                ]),
              ),
              _chip(tpp.statusLabel, statusColor, typography),
              if (!tpp.isFinal) ...[
                SizedBox(width: 6.w),
                _chip('Sementara', colors.warning, typography),
              ],
            ]),
            SizedBox(height: AppSpacing.s16.h),
            Container(
              padding: EdgeInsets.all(AppSpacing.s12.w),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(AppRadius.r8),
              ),
              child: Column(children: [
                _row('TPP maksimal bulan ini', formatRupiah(tpp.batasKena), typography, colors.onSurface),
                SizedBox(height: AppSpacing.s8.h),
                _row('Disiplin (potongan ${_pct(tpp.potonganDisiplinPct)})', formatRupiah(tpp.nilaiDisiplin), typography, const Color(0xFF0891B2)),
                SizedBox(height: AppSpacing.s8.h),
                _row('Kinerja (${tpp.hp}/${tpp.hke} hari, ${_pct(tpp.capaianKinerjaPct)})', formatRupiah(tpp.nilaiKinerja), typography, const Color(0xFF7C3AED)),
                SizedBox(height: AppSpacing.s8.h),
                _row('PPh 21 + iuran', '− ${formatRupiah(tpp.pph + tpp.iuran)}', typography, colors.error),
                Divider(height: AppSpacing.s16.h, color: colors.outline.withValues(alpha: 0.15)),
                _row('Estimasi diterima', formatRupiah(tpp.nettoDibayar), typography, colors.success, bold: true),
              ]),
            ),
            SizedBox(height: AppSpacing.s12.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Get.to(() => TppDailyDetailScreen(
                      initialMonth: ctrl.selectedMonth.value,
                      initialYear: ctrl.selectedYear.value,
                    )),
                icon: Icon(Icons.analytics_rounded, size: 18.w),
                label: const Text('Rincian Lengkap'),
              ),
            ),
          ],
        ),
      );
    });
  }

  static String _pct(double v) => '${v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1)}%';

  Widget _chip(String text, Color color, AppTypography t) => Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.r8)),
        child: Text(text, style: t.labelSmall.copyWith(color: color, fontWeight: FontWeight.w600)),
      );

  Widget _row(String label, String value, AppTypography t, Color color, {bool bold = false}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: t.bodySmall)),
          Text(value, style: t.bodyMedium.copyWith(color: color, fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
        ],
      );
}
