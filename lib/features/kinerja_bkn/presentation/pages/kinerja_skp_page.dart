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
import '../../data/services/kinerja_bkn_service.dart';
import '../../data/models/kinerja_bkn_models.dart';
import '../controllers/kinerja_bkn_controller.dart';
import '../widgets/skp_widgets.dart';
import 'kinerja_penilaian_page.dart';
import 'kinerja_skp_detail_page.dart';

/// SKP milik sendiri (cermin BKN, hanya baca).
class KinerjaSkpPage extends StatefulWidget {
  const KinerjaSkpPage({super.key, this.userId, this.name});

  /// null = SKP sendiri; selain itu SKP pegawai lain (atasan/admin), tanpa tombol tarik.
  final int? userId;
  final String? name;

  @override
  State<KinerjaSkpPage> createState() => _KinerjaSkpPageState();
}

class _KinerjaSkpPageState extends State<KinerjaSkpPage> {
  late final KinerjaSkpController c;
  late final String _tag = 'kinerja_skp_bkn_${widget.userId ?? 'me'}';

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<KinerjaSkpController>(tag: _tag)) {
      Get.delete<KinerjaSkpController>(tag: _tag);
    }
    c = Get.put(
      KinerjaSkpController(service: Get.find<KinerjaBknService>(), userId: widget.userId),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<KinerjaSkpController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppTopAppBar(
        title: widget.name == null ? 'SKP Saya' : 'SKP ${widget.name}',
        variant: AppTopAppBarVariant.withBack,
        actions: [
          IconButton(
            tooltip: 'Laporan Penilaian',
            icon: const Icon(Icons.workspace_premium_outlined),
            onPressed: () => Get.to(() => KinerjaPenilaianPage(userId: widget.userId, name: widget.name)),
          ),
        ],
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
          if (widget.userId == null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16.w),
              child: Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: c.syncing.value ? null : c.sync,
                    icon: c.syncing.value
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.sync_rounded),
                    label: Text(c.syncing.value ? 'Menarik dari BKN…' : 'Tarik SKP ${c.year.value} dari BKN'),
                  ),
                ),
              ),
            ),
          SizedBox(height: AppSpacing.s8.h),
          Expanded(
            child: Obx(() {
              if (c.loading.value && c.items.isEmpty) return const Center(child: CircularProgressIndicator());
              if (c.error.value != null && c.items.isEmpty) return AppErrorState(message: c.error.value!, onRetry: c.load);
              if (c.items.isEmpty) {
                return const AppEmptyState(title: 'Belum ada SKP', subtitle: 'SKP diisi dan disetujui di e-Kinerja BKN.');
              }
              return RefreshIndicator(
                onRefresh: c.load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(AppSpacing.s16.w, 0, AppSpacing.s16.w, AppSpacing.s32.h),
                  children: [
                    for (final s in c.items)
                      Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.s12.h),
                        child: _SkpSummaryCard(
                          skp: s,
                          onTap: () => Get.to(() => KinerjaSkpDetailPage(skp: s)),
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

class _SkpSummaryCard extends StatelessWidget {
  const _SkpSummaryCard({required this.skp, required this.onTap});
  final KinerjaSkp skp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final muted = typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65));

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
                    Expanded(child: Text(skpPeriodeLabel(skp), style: typography.titleSmall)),
                    SizedBox(width: AppSpacing.s8.w),
                    SkpStatusBadge(skp: skp),
                  ],
                ),
                if (skp.jabatan != null) ...[
                  SizedBox(height: AppSpacing.s4.h),
                  Text(skp.jabatan!, style: typography.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
                if (skp.atasanNama != null) Text('Atasan: ${skp.atasanNama}', style: muted, maxLines: 1, overflow: TextOverflow.ellipsis),
                SizedBox(height: AppSpacing.s8.h),
                Text(
                  skp.hasDetail ? '${skp.rhks.length} RHK · ${skp.indikatorCount} indikator' : 'Detail belum ditarik dari BKN',
                  style: muted.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: colors.onSurface.withValues(alpha: 0.5)),
        ],
      ),
    );
  }
}
