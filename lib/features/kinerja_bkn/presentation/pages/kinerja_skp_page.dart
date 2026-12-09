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
import '../controllers/kinerja_bkn_controller.dart';

/// SKP milik sendiri (cermin BKN, hanya baca).
class KinerjaSkpPage extends StatefulWidget {
  const KinerjaSkpPage({super.key});

  @override
  State<KinerjaSkpPage> createState() => _KinerjaSkpPageState();
}

class _KinerjaSkpPageState extends State<KinerjaSkpPage> {
  late final KinerjaSkpController c;
  static const _tag = 'kinerja_skp_bkn';

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<KinerjaSkpController>(tag: _tag)) {
      Get.delete<KinerjaSkpController>(tag: _tag);
    }
    c = Get.put(KinerjaSkpController(service: Get.find<KinerjaBknService>()), tag: _tag);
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
      appBar: const AppTopAppBar(title: 'SKP Saya', variant: AppTopAppBarVariant.withBack),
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
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${s.periodeAwal ?? '-'} s.d. ${s.periodeAkhir ?? '-'}', style: typography.titleSmall),
                              if (s.status != null) Text('Status: ${s.status}', style: typography.bodySmall),
                              if (s.jabatan != null)
                                Text(s.jabatan!, style: typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.7))),
                              if (s.atasanNama != null)
                                Text(
                                  'Atasan: ${s.atasanNama}',
                                  style: typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.7)),
                                ),
                              SizedBox(height: AppSpacing.s8.h),
                              for (final r in s.rhks) ...[
                                Divider(color: colors.outline.withValues(alpha: 0.3)),
                                Text(r.rhk ?? '-', style: typography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                                for (final i in r.indikators)
                                  Padding(
                                    padding: EdgeInsets.only(top: 4.h),
                                    child: Text(
                                      '• ${i.indikator ?? '-'}${i.target != null ? ' (target ${i.target}${i.satuan != null ? ' ${i.satuan}' : ''})' : ''}',
                                      style: typography.bodySmall,
                                    ),
                                  ),
                              ],
                            ],
                          ),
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
