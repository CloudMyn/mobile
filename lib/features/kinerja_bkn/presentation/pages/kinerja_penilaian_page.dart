import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/molecules/app_empty_state.dart';
import '../../../../design_system/components/molecules/app_error_state.dart';
import '../../../../design_system/components/organisms/app_top_app_bar.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_typography.dart';
import '../../data/models/kinerja_bkn_models.dart';
import '../../data/services/kinerja_bkn_service.dart';
import '../controllers/kinerja_bkn_controller.dart';
import '../widgets/skp_widgets.dart';
import 'kinerja_penilaian_detail_page.dart';

/// Laporan hasil penilaian SKP per periode (cermin BKN, hanya baca).
class KinerjaPenilaianPage extends StatefulWidget {
  const KinerjaPenilaianPage({super.key, this.userId, this.name});

  /// null = milik sendiri.
  final int? userId;
  final String? name;

  @override
  State<KinerjaPenilaianPage> createState() => _KinerjaPenilaianPageState();
}

class _KinerjaPenilaianPageState extends State<KinerjaPenilaianPage> {
  late final KinerjaPenilaianController c;
  late final String _tag = 'kinerja_penilaian_${widget.userId ?? 'me'}';

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<KinerjaPenilaianController>(tag: _tag)) Get.delete<KinerjaPenilaianController>(tag: _tag);
    c = Get.put(
      KinerjaPenilaianController(service: Get.find<KinerjaBknService>(), userId: widget.userId),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<KinerjaPenilaianController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppTopAppBar(
        title: widget.name == null ? 'Laporan Penilaian' : 'Penilaian ${widget.name}',
        variant: AppTopAppBarVariant.withBack,
      ),
      body: Column(
        children: [
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(onPressed: () => c.shiftYear(-1), icon: const Icon(Icons.chevron_left_rounded)),
                Text('Tahun ${c.year.value}', style: typography.titleMedium),
                IconButton(
                  onPressed: c.year.value >= DateTime.now().year ? null : () => c.shiftYear(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (c.loading.value && c.items.isEmpty) return const Center(child: CircularProgressIndicator());
              if (c.error.value != null && c.items.isEmpty) return AppErrorState(message: c.error.value!, onRetry: c.load);
              if (c.items.isEmpty) {
                return const AppEmptyState(
                  title: 'Belum ada laporan penilaian',
                  subtitle: 'Laporan muncul bila ada SKP dan periode penilaian di e-Kinerja BKN.',
                );
              }
              final multiSkp = c.items.map((e) => e.skpId).toSet().length > 1;
              return RefreshIndicator(
                onRefresh: c.load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(AppSpacing.s16.w, 0, AppSpacing.s16.w, AppSpacing.s32.h),
                  children: [
                    for (final item in c.items)
                      Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.s12.h),
                        child: _PenilaianCard(
                          item: item,
                          showJabatan: multiSkp,
                          onTap: () =>
                              Get.to(() => KinerjaPenilaianDetailPage(skpId: item.skpId, periode: item.periode, userId: widget.userId)),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _PenilaianCard extends StatelessWidget {
  const _PenilaianCard({required this.item, required this.showJabatan, required this.onTap});
  final PenilaianItem item;
  final bool showJabatan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final muted = typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65));
    final p = item.penilaian;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(periodeLabel(item.periode.nama), style: typography.titleSmall)),
                    SizedBox(width: AppSpacing.s8.w),
                    PredikatBadge(predikat: p?.predikat),
                  ],
                ),
                Text(periodeRangeLabel(item.periode), style: muted),
                if (showJabatan && item.skpJabatan != null)
                  Text('SKP: ${item.skpJabatan}', style: muted, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (p != null) ...[
                  SizedBox(height: AppSpacing.s8.h),
                  _ScoreRow(label: 'Hasil kerja', value: p.hasilKerja),
                  _ScoreRow(label: 'Perilaku kerja', value: p.perilakuKerja),
                ],
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: colors.onSurface.withValues(alpha: 0.5)),
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.label, required this.value});
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    return Padding(
      padding: EdgeInsets.only(top: 2.h),
      child: Row(
        children: [
          SizedBox(
            width: 110.w,
            child: Text(label, style: typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65))),
          ),
          Expanded(
            child: Text(
              penilaianLabel(value),
              style: typography.bodySmall.copyWith(color: penilaianColor(colors, value), fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
