import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/app_skeleton.dart';
import '../../../../design_system/components/molecules/app_empty_state.dart';
import '../../../../design_system/components/molecules/app_error_state.dart';
import '../../../../design_system/components/organisms/app_top_app_bar.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_typography.dart';
import '../../data/services/kinerja_bkn_service.dart';
import '../controllers/kinerja_bkn_controller.dart';
import 'kinerja_bkn_page.dart';

/// Ringkasan kinerja bawahan bulan terpilih (hanya baca); ketuk untuk melihat harian.
class KinerjaBawahanBknPage extends StatefulWidget {
  const KinerjaBawahanBknPage({super.key});

  @override
  State<KinerjaBawahanBknPage> createState() => _KinerjaBawahanBknPageState();
}

class _KinerjaBawahanBknPageState extends State<KinerjaBawahanBknPage> {
  late final KinerjaBawahanBknController c;
  static const _tag = 'kinerja_bawahan_bkn';

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<KinerjaBawahanBknController>(tag: _tag)) {
      Get.delete<KinerjaBawahanBknController>(tag: _tag);
    }
    c = Get.put(KinerjaBawahanBknController(service: Get.find<KinerjaBknService>()), tag: _tag);
  }

  @override
  void dispose() {
    Get.delete<KinerjaBawahanBknController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppTopAppBar(title: 'Kinerja Bawahan', variant: AppTopAppBarVariant.withBack),
      body: Column(
        children: [
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(onPressed: () => c.shiftMonth(-1), icon: const Icon(Icons.chevron_left_rounded)),
                Text(bulanLabel(c.month.value), style: typography.titleMedium),
                IconButton(
                  onPressed: (c.month.value.year == DateTime.now().year && c.month.value.month == DateTime.now().month)
                      ? null
                      : () => c.shiftMonth(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16.w),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Cari nama atau NIP', prefixIcon: Icon(Icons.search_rounded)),
              onChanged: (v) => c.query.value = v,
            ),
          ),
          SizedBox(height: AppSpacing.s8.h),
          Expanded(
            child: Obx(() {
              if (c.loading.value && c.items.isEmpty) {
                return ListView(
                  padding: EdgeInsets.all(AppSpacing.s16.w),
                  children: List.generate(
                    5,
                    (_) => Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: AppSkeleton(height: 72.h),
                    ),
                  ),
                );
              }
              if (c.error.value != null && c.items.isEmpty) {
                return AppErrorState(message: c.error.value!, onRetry: c.load);
              }
              final rows = c.filtered;
              if (rows.isEmpty) return const AppEmptyState(title: 'Tidak ada bawahan');
              return RefreshIndicator(
                onRefresh: c.load,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(AppSpacing.s16.w, 0, AppSpacing.s16.w, AppSpacing.s32.h),
                  itemCount: rows.length,
                  itemBuilder: (_, i) {
                    final r = rows[i];
                    final hasCapaian = r.hke > 0; // HKE 0 → 100% dari server bukan capaian nyata
                    final color = !hasCapaian
                        ? colors.onSurface.withValues(alpha: 0.4)
                        : (r.capaianPct >= 80 ? colors.success : (r.capaianPct >= 50 ? colors.warning : colors.error));
                    return Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.s8.h),
                      child: AppCard(
                        outlined: true,
                        onTap: () => Get.to(() => KinerjaBknPage(userId: r.userId, name: r.name)),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.name, style: typography.titleSmall),
                                  Text(
                                    r.nipMatched ? '${r.nip ?? '-'} · HP ${r.hp}/${r.hke}' : 'NIP belum terhubung ke BKN',
                                    style: typography.caption.copyWith(color: colors.onSurface.withValues(alpha: 0.6)),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              hasCapaian ? '${r.capaianPct.toStringAsFixed(0)}%' : '—',
                              style: typography.titleMedium.copyWith(color: color, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
