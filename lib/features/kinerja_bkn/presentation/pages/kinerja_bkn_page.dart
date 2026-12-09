import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../design_system/components/app_button.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/app_skeleton.dart';
import '../../../../design_system/components/molecules/app_empty_state.dart';
import '../../../../design_system/components/molecules/app_error_state.dart';
import '../../../../design_system/components/organisms/app_top_app_bar.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radius.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_typography.dart';
import '../../data/models/kinerja_bkn_models.dart';
import '../../data/services/kinerja_bkn_service.dart';
import '../controllers/kinerja_bkn_controller.dart';
import 'kinerja_bawahan_bkn_page.dart';
import 'kinerja_penilaian_page.dart';
import 'kinerja_skp_page.dart';

const _ekinerjaUrl = 'https://kinerja.bkn.go.id';
const _bulan = [
  '',
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];
const _hari = ['', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

String bulanLabel(DateTime d) => '${_bulan[d.month]} ${d.year}';
String two(int v) => v.toString().padLeft(2, '0');

/// Kinerja bulanan dari e-Kinerja BKN. `userId` null = milik sendiri (tab); selain itu bawahan (hanya baca).
class KinerjaBknPage extends StatefulWidget {
  const KinerjaBknPage({super.key, this.userId, this.name});

  final int? userId;
  final String? name;

  @override
  State<KinerjaBknPage> createState() => _KinerjaBknPageState();
}

class _KinerjaBknPageState extends State<KinerjaBknPage> {
  late final KinerjaBknController c;
  late final String tag;

  @override
  void initState() {
    super.initState();
    tag = 'kinerja_bkn_${widget.userId ?? 'me'}';
    if (Get.isRegistered<KinerjaBknController>(tag: tag)) {
      Get.delete<KinerjaBknController>(tag: tag);
    }
    c = Get.put(
      KinerjaBknController(service: Get.find<KinerjaBknService>(), userId: widget.userId),
      tag: tag,
    );
  }

  @override
  void dispose() {
    Get.delete<KinerjaBknController>(tag: tag);
    super.dispose();
  }

  Future<void> _openEkinerja() async {
    await launchUrl(Uri.parse(_ekinerjaUrl), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final mine = widget.userId == null;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppTopAppBar(
        title: mine ? 'Kinerja' : (widget.name ?? 'Kinerja Pegawai'),
        variant: mine ? AppTopAppBarVariant.standard : AppTopAppBarVariant.withBack,
        centerTitle: true,
      ),
      body: Obx(() {
        final d = c.data.value;
        if (c.loading.value && d == null) return _skeleton();
        if (c.error.value != null && d == null) {
          return AppErrorState(message: c.error.value!, onRetry: c.load);
        }
        return RefreshIndicator(
          onRefresh: c.pullRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(AppSpacing.s16.w, AppSpacing.s8.h, AppSpacing.s16.w, AppSpacing.s32.h),
            children: [
              _MonthSwitcher(c: c),
              if (mine) ...[
                SizedBox(height: AppSpacing.s8.h),
                Obx(
                  () => AppButton(
                    label: c.syncingMonth.value
                        ? 'Menarik data ${bulanLabel(c.month.value)}…'
                        : 'Tarik data ${bulanLabel(c.month.value)} dari BKN',
                    icon: Icons.cloud_download_outlined,
                    style: AppButtonStyle.outlined,
                    fullWidth: true,
                    isLoading: c.syncingMonth.value,
                    onPressed: c.syncingMonth.value ? null : c.syncMonth,
                  ),
                ),
              ],
              SizedBox(height: AppSpacing.s12.h),
              if (d != null) ...[
                _SourceBadge(summary: d.summary),
                SizedBox(height: AppSpacing.s12.h),
                _SummaryCard(summary: d.summary),
                SizedBox(height: AppSpacing.s12.h),
              ],
              if (mine) ...[
                AppButton(label: 'Isi di e-Kinerja BKN', icon: Icons.open_in_new_rounded, onPressed: _openEkinerja),
                SizedBox(height: AppSpacing.s8.h),
                Text(
                  'Kinerja harian diinput di aplikasi e-Kinerja BKN; data di sini disinkronkan otomatis.',
                  style: Theme.of(context).extension<AppTypography>()!.caption.copyWith(color: colors.onSurface.withValues(alpha: 0.6)),
                ),
                SizedBox(height: AppSpacing.s12.h),
                _NavTile(icon: Icons.assignment_outlined, label: 'SKP Saya', onTap: () => Get.to(() => const KinerjaSkpPage())),
                _NavTile(
                  icon: Icons.workspace_premium_outlined,
                  label: 'Laporan Penilaian',
                  onTap: () => Get.to(() => const KinerjaPenilaianPage()),
                ),
                Obx(
                  () => c.hasBawahan.value
                      ? _NavTile(
                          icon: Icons.groups_outlined,
                          label: 'Kinerja Bawahan',
                          onTap: () => Get.to(() => const KinerjaBawahanBknPage()),
                        )
                      : const SizedBox.shrink(),
                ),
                SizedBox(height: AppSpacing.s12.h),
              ],
              if (!mine) ...[
                _NavTile(
                  icon: Icons.assignment_outlined,
                  label: 'SKP',
                  onTap: () => Get.to(() => KinerjaSkpPage(userId: widget.userId, name: widget.name)),
                ),
                _NavTile(
                  icon: Icons.workspace_premium_outlined,
                  label: 'Laporan Penilaian',
                  onTap: () => Get.to(() => KinerjaPenilaianPage(userId: widget.userId, name: widget.name)),
                ),
                SizedBox(height: AppSpacing.s4.h),
              ],
              if (d != null && !d.summary.nipMatched)
                AppCard(
                  outlined: true,
                  child: Text(
                    'NIP belum terhubung dengan data BKN, sehingga kinerja belum tampil. Hubungi admin kepegawaian.',
                    style: Theme.of(context).extension<AppTypography>()!.bodySmall.copyWith(color: colors.error),
                  ),
                ),
              if (d != null) ..._days(d, colors),
            ],
          ),
        );
      }),
    );
  }

  List<Widget> _days(KinerjaBulan d, AppColors colors) {
    final days = d.days.where((x) => x.isHk || x.items.isNotEmpty).toList().reversed.toList();
    if (days.isEmpty) {
      return [const AppEmptyState(title: 'Belum ada data', subtitle: 'Tidak ada hari kerja pada bulan ini.')];
    }
    return [for (final day in days) _DayCard(day: day, c: c)];
  }

  Widget _skeleton() => ListView(
    padding: EdgeInsets.all(AppSpacing.s16.w),
    children: List.generate(
      4,
      (_) => Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.s12.h),
        child: AppSkeleton(height: 90.h),
      ),
    ),
  );
}

class _MonthSwitcher extends StatelessWidget {
  const _MonthSwitcher({required this.c});
  final KinerjaBknController c;

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).extension<AppTypography>()!;
    return Obx(() {
      final now = DateTime.now();
      final atMax = c.month.value.year == now.year && c.month.value.month == now.month;
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(onPressed: () => c.shiftMonth(-1), icon: const Icon(Icons.chevron_left_rounded)),
          Text(bulanLabel(c.month.value), style: typography.titleMedium),
          IconButton(onPressed: atMax ? null : () => c.shiftMonth(1), icon: const Icon(Icons.chevron_right_rounded)),
        ],
      );
    });
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.summary});
  final KinerjaSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final t = summary.lastSyncedAt;
    final text = t == null
        ? 'Sumber: e-Kinerja BKN · belum pernah sinkron'
        : 'Sumber: e-Kinerja BKN · sinkron ${two(t.day)}/${two(t.month)} ${two(t.hour)}:${two(t.minute)}';
    return Row(
      children: [
        Icon(Icons.sync_rounded, size: 14, color: colors.onSurface.withValues(alpha: 0.6)),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(text, style: typography.caption.copyWith(color: colors.onSurface.withValues(alpha: 0.6))),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});
  final KinerjaSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final pct = summary.capaianPct;
    // Tanpa HKE server mengembalikan 100% (aturan TPP); itu bukan capaian nyata.
    final hasCapaian = summary.hke > 0;
    final color = !hasCapaian
        ? colors.onSurface.withValues(alpha: 0.4)
        : (pct >= 80 ? colors.success : (pct >= 50 ? colors.warning : colors.error));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Capaian Kinerja', style: typography.titleSmall),
              Text(
                hasCapaian ? '${pct.toStringAsFixed(pct == pct.roundToDouble() ? 0 : 1)}%' : '—',
                style: typography.h2.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (!hasCapaian)
            Text('Belum ada hari kerja efektif', style: typography.caption.copyWith(color: colors.onSurface.withValues(alpha: 0.6))),
          SizedBox(height: AppSpacing.s8.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.r8),
            child: LinearProgressIndicator(
              value: hasCapaian ? (pct / 100).clamp(0, 1) : 0,
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
          SizedBox(height: AppSpacing.s12.h),
          Row(
            children: [
              _stat('Hari kerja (HK)', '${summary.hk}', typography, colors),
              _stat('Hari efektif (HKE)', '${summary.hke}', typography, colors),
              _stat('Ada kinerja (HP)', '${summary.hp}', typography, colors),
            ],
          ),
          if (summary.cutoffAt != null) ...[
            SizedBox(height: AppSpacing.s8.h),
            Text(
              'Input setelah ${two(summary.cutoffAt!.day)}/${two(summary.cutoffAt!.month)} ${two(summary.cutoffAt!.hour)}:${two(summary.cutoffAt!.minute)} tidak dihitung untuk TPP bulan ini.',
              style: typography.caption.copyWith(color: colors.onSurface.withValues(alpha: 0.6)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(String label, String value, AppTypography t, AppColors colors) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: t.titleLarge.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: t.caption.copyWith(color: colors.onSurface.withValues(alpha: 0.6))),
      ],
    ),
  );
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).extension<AppTypography>()!;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.s8.h),
      child: AppCard(
        outlined: true,
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon),
            SizedBox(width: AppSpacing.s12.w),
            Expanded(child: Text(label, style: typography.titleSmall)),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.c});
  final KinerjaDay day;
  final KinerjaBknController c;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;

    final (String label, Color color) = !day.isHke
        ? (day.isHk ? 'Tidak dihitung (${day.dayStatus ?? '-'})' : 'Libur', colors.onSurface.withValues(alpha: 0.5))
        : day.counted
        ? ('Terhitung', colors.success)
        : (day.items.isEmpty ? 'Belum ada kinerja' : 'Tidak valid', colors.error);

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.s8.h),
      child: AppCard(
        outlined: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('${_hari[day.date.weekday]}, ${day.date.day} ${_bulan[day.date.month]}', style: typography.titleSmall),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.r8)),
                  child: Text(
                    label,
                    style: typography.labelSmall.copyWith(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
                if (c.canSyncDay(day.date))
                  Obx(() {
                    final busy = c.syncingDays.contains(KinerjaBknController.dayKey(day.date));
                    return SizedBox(
                      width: 36.w,
                      height: 32.h,
                      child: busy
                          ? Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: colors.primary),
                              ),
                            )
                          : IconButton(
                              padding: EdgeInsets.zero,
                              tooltip: 'Tarik data tanggal ini dari BKN',
                              iconSize: 18,
                              onPressed: c.syncingMonth.value ? null : () => c.syncDay(day.date),
                              icon: Icon(Icons.sync_rounded, color: colors.onSurface.withValues(alpha: 0.7)),
                            ),
                    );
                  }),
              ],
            ),
            for (final item in day.items) ...[
              SizedBox(height: AppSpacing.s8.h),
              InkWell(
                onTap: () => _showItem(context, item),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      item.counted ? Icons.check_circle_outline : Icons.schedule_rounded,
                      size: 16,
                      color: item.counted ? colors.success : colors.warning,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.kegiatan, maxLines: 2, overflow: TextOverflow.ellipsis, style: typography.bodyMedium),
                          Text(
                            [
                              item.waktuText,
                              item.realisasiText,
                              if (item.lateInput) 'diinput terlambat',
                            ].where((e) => e.isNotEmpty).join(' · '),
                            style: typography.caption.copyWith(color: colors.onSurface.withValues(alpha: 0.6)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showItem(BuildContext context, KinerjaItem item) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r16))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.kegiatan, style: typography.titleMedium),
              SizedBox(height: AppSpacing.s12.h),
              _row('Tanggal', '${day.date.day} ${_bulan[day.date.month]} ${day.date.year}', typography, colors),
              if (item.waktuText.isNotEmpty) _row('Waktu', item.waktuText, typography, colors),
              if (item.realisasiText.isNotEmpty) _row('Realisasi', item.realisasiText, typography, colors),
              if (item.renaksi?.deskripsi != null) _row('Rencana aksi', item.renaksi!.deskripsi!, typography, colors),
              _row('Status', item.counted ? 'Dihitung untuk TPP' : 'Tidak dihitung (diinput melewati batas)', typography, colors),
              if (item.buktiEviden != null && item.buktiEviden!.isNotEmpty) ...[
                SizedBox(height: AppSpacing.s12.h),
                AppButton(
                  label: 'Buka bukti eviden',
                  icon: Icons.attach_file_rounded,
                  onPressed: () => launchUrl(Uri.parse(item.buktiEviden!), mode: LaunchMode.externalApplication),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v, AppTypography t, AppColors colors) => Padding(
    padding: EdgeInsets.only(bottom: 6.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100.w,
          child: Text(k, style: t.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.6))),
        ),
        Expanded(child: Text(v, style: t.bodyMedium)),
      ],
    ),
  );
}
