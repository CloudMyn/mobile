import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/app_feedback.dart';
import '../../../../design_system/components/molecules/app_empty_state.dart';
import '../../../../design_system/components/molecules/app_error_state.dart';
import '../../../../design_system/components/organisms/app_tabs.dart';
import '../../../../design_system/components/organisms/app_top_app_bar.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_typography.dart';
import '../../data/models/kinerja_bkn_models.dart';
import '../../data/services/kinerja_bkn_service.dart';
import '../controllers/kinerja_bkn_controller.dart';
import '../widgets/skp_widgets.dart';

/// Rincian laporan hasil penilaian satu SKP pada satu periode.
class KinerjaPenilaianDetailPage extends StatefulWidget {
  const KinerjaPenilaianDetailPage({super.key, required this.skpId, required this.periode, this.userId});
  final String skpId;
  final PenilaianPeriode periode;
  final int? userId;

  @override
  State<KinerjaPenilaianDetailPage> createState() => _KinerjaPenilaianDetailPageState();
}

class _KinerjaPenilaianDetailPageState extends State<KinerjaPenilaianDetailPage> {
  late final KinerjaPenilaianDetailController c;
  late final String _tag = 'penilaian_${widget.userId ?? 'me'}_${widget.skpId}_${widget.periode.id}';

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<KinerjaPenilaianDetailController>(tag: _tag)) Get.delete<KinerjaPenilaianDetailController>(tag: _tag);
    c = Get.put(
      KinerjaPenilaianDetailController(
        service: Get.find<KinerjaBknService>(),
        skpId: widget.skpId,
        periodeId: widget.periode.id,
        userId: widget.userId,
      ),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<KinerjaPenilaianDetailController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppTopAppBar(
        title: periodeLabel(widget.periode.nama),
        variant: AppTopAppBarVariant.withBack,
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'Perbarui dari BKN',
              onPressed: c.refreshing.value || c.loading.value ? null : c.refreshFromBkn,
              icon: c.refreshing.value
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.sync_rounded),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final d = c.detail.value;
        if (c.loading.value && d == null) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [CircularProgressIndicator(), SizedBox(height: 12), Text('Mengambil data dari e-Kinerja BKN…')],
            ),
          );
        }
        if (d == null) return AppErrorState(message: c.error.value ?? 'Gagal memuat.', onRetry: c.load);

        return Column(
          children: [
            if (d.stale || !d.complete) _StatusBanner(detail: d),
            Expanded(
              child: AppTabs(
                isScrollable: true,
                tabs: [
                  const AppTabItem(label: 'Ringkasan'),
                  AppTabItem(label: 'Rencana Aksi (${d.ringkasan.rencanaAksi})'),
                  AppTabItem(label: 'Feedback (${d.ringkasan.feedback})'),
                  AppTabItem(label: 'Eviden (${d.ringkasan.eviden})'),
                ],
                children: [
                  _RingkasanTab(d: d),
                  _RencanaAksiTab(d: d),
                  _FeedbackTab(d: d),
                  _EvidenTab(d: d),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.detail});
  final PenilaianDetail detail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final when = detail.fetchedAt == null ? '' : ' (data ${skpDateTimeLabel(detail.fetchedAt!)})';
    final text = detail.stale
        ? '${detail.message ?? 'BKN sedang tidak dapat dihubungi.'} Menampilkan data terakhir$when.'
        : (detail.message ?? 'Sebagian data gagal ditarik dari BKN.');
    return Container(
      width: double.infinity,
      color: colors.warning.withValues(alpha: 0.12),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16.w, vertical: AppSpacing.s8.h),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 18, color: colors.warning),
          SizedBox(width: AppSpacing.s8.w),
          Expanded(child: Text(text, style: typography.bodySmall)),
        ],
      ),
    );
  }
}

EdgeInsets _listPadding() => EdgeInsets.fromLTRB(AppSpacing.s16.w, AppSpacing.s12.h, AppSpacing.s16.w, AppSpacing.s32.h);

class _RingkasanTab extends StatelessWidget {
  const _RingkasanTab({required this.d});
  final PenilaianDetail d;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final muted = typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65));
    final p = d.penilaian;
    final r = d.ringkasan;

    return ListView(
      padding: _listPadding(),
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(periodeLabel(d.periode.nama), style: typography.titleMedium),
              Text(periodeRangeLabel(d.periode), style: muted),
              SizedBox(height: AppSpacing.s16.h),
              Center(
                child: Column(
                  children: [
                    Text('Predikat Kinerja', style: muted),
                    SizedBox(height: AppSpacing.s4.h),
                    Text(
                      p?.predikat == null ? 'Belum dinilai' : penilaianLabel(p!.predikat),
                      style: typography.headlineSmall.copyWith(color: penilaianColor(colors, p?.predikat), fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.s16.h),
              Row(
                children: [
                  Expanded(
                    child: _ScoreBox(label: 'Hasil Kerja', value: p?.hasilKerja),
                  ),
                  SizedBox(width: AppSpacing.s8.w),
                  Expanded(
                    child: _ScoreBox(label: 'Perilaku Kerja', value: p?.perilakuKerja),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.s12.h),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Capaian Periode', style: typography.titleSmall),
              SizedBox(height: AppSpacing.s8.h),
              _ProgressRow(label: 'Rencana aksi selesai', done: r.rencanaAksiSelesai, total: r.rencanaAksi),
              SizedBox(height: AppSpacing.s8.h),
              _ProgressRow(label: 'Rencana aksi dengan realisasi', done: r.realisasi, total: r.rencanaAksi),
              SizedBox(height: AppSpacing.s12.h),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s4,
                children: [
                  SkpPill(label: '${r.feedback} feedback atasan', color: colors.primary, icon: Icons.forum_outlined),
                  SkpPill(label: '${r.eviden} eviden', color: colors.primary, icon: Icons.attach_file_rounded),
                  if (d.isKinerjaHarian != null)
                    SkpPill(
                      label: d.isKinerjaHarian! ? 'Realisasi dari kinerja harian' : 'Realisasi diisi manual',
                      color: colors.onSurface.withValues(alpha: 0.6),
                      icon: Icons.edit_calendar_outlined,
                    ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.s12.h),
        if (d.skpJabatan != null || d.atasanNama != null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (d.skpJabatan != null) ...[Text('Jabatan', style: muted), Text(d.skpJabatan!, style: typography.bodyMedium)],
                if (d.atasanNama != null) ...[
                  SizedBox(height: AppSpacing.s8.h),
                  Text('Pejabat Penilai', style: muted),
                  Text(d.atasanNama!, style: typography.bodyMedium),
                ],
              ],
            ),
          ),
        SizedBox(height: AppSpacing.s16.h),
        Text(
          d.fetchedAt == null ? 'Data hanya-baca dari e-Kinerja BKN.' : 'Rincian dari e-Kinerja BKN, ${skpDateTimeLabel(d.fetchedAt!)}.',
          textAlign: TextAlign.center,
          style: muted,
        ),
      ],
    );
  }
}

class _ScoreBox extends StatelessWidget {
  const _ScoreBox({required this.label, required this.value});
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final color = penilaianColor(colors, value);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Text(label, style: typography.labelSmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65))),
          SizedBox(height: AppSpacing.s4.h),
          Text(
            value == null ? '-' : penilaianLabel(value),
            textAlign: TextAlign.center,
            style: typography.bodySmall.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.label, required this.done, required this.total});
  final String label;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: typography.bodySmall)),
            Text('$done / $total', style: typography.bodySmall.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
        SizedBox(height: 4.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : done / total,
            minHeight: 6,
            backgroundColor: colors.outline.withValues(alpha: 0.2),
            color: colors.success,
          ),
        ),
      ],
    );
  }
}

class _RencanaAksiTab extends StatelessWidget {
  const _RencanaAksiTab({required this.d});
  final PenilaianDetail d;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final muted = typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65));
    if (d.ringkasan.rencanaAksi == 0) {
      return const AppEmptyState(title: 'Belum ada rencana aksi', subtitle: 'Rencana aksi periode ini disusun di e-Kinerja BKN.');
    }

    return ListView(
      padding: _listPadding(),
      children: [
        for (final rhk in d.rhks)
          if (rhk.indikators.any((i) => i.rencanaAksi.isNotEmpty))
            Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.s12.h),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (rhk.isTambahan) ...[SkpPill(label: 'Tambahan', color: colors.secondary), SizedBox(height: AppSpacing.s4.h)],
                    Text(rhk.rhk ?? '-', style: typography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                    for (final ind in rhk.indikators)
                      if (ind.rencanaAksi.isNotEmpty) ...[
                        SizedBox(height: AppSpacing.s8.h),
                        Text('Indikator: ${ind.indikator ?? '-'}', style: muted),
                        for (final r in ind.rencanaAksi) _RenaksiTile(r: r),
                      ],
                  ],
                ),
              ),
            ),
        if (d.rencanaAksiLain.isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rencana aksi lainnya', style: typography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                for (final r in d.rencanaAksiLain) _RenaksiTile(r: r),
              ],
            ),
          ),
      ],
    );
  }
}

class _RenaksiTile extends StatelessWidget {
  const _RenaksiTile({required this.r});
  final RencanaAksi r;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    return Container(
      margin: EdgeInsets.only(top: AppSpacing.s8.h),
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outline.withValues(alpha: 0.25)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                r.isSelesai ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: r.isSelesai ? colors.success : colors.onSurface.withValues(alpha: 0.4),
              ),
              SizedBox(width: AppSpacing.s8.w),
              Expanded(child: Text(r.deskripsi, style: typography.bodySmall)),
            ],
          ),
          SizedBox(height: AppSpacing.s8.h),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s4,
            children: [
              if (r.targetLabel != null) SkpPill(label: 'Target ${r.targetLabel}', color: colors.primary),
              SkpPill(
                label: r.realisasiLabel == null ? 'Belum ada realisasi' : 'Realisasi ${r.realisasiLabel}',
                color: r.realisasiLabel == null ? colors.onSurface.withValues(alpha: 0.6) : colors.success,
              ),
              if (r.jenis == 'organisasi') SkpPill(label: 'Organisasi', color: colors.secondary),
            ],
          ),
          if (r.buktiUrl != null || r.eviden != null) ...[
            SizedBox(height: AppSpacing.s4.h),
            _EvidenLink(label: r.eviden ?? 'Bukti dukung', url: r.buktiUrl),
          ],
        ],
      ),
    );
  }
}

class _FeedbackTab extends StatelessWidget {
  const _FeedbackTab({required this.d});
  final PenilaianDetail d;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final muted = typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65));
    final hasil = [
      for (final rhk in d.rhks)
        for (final ind in rhk.indikators)
          if (ind.feedback.isNotEmpty) (rhk: rhk.rhk, ind: ind.indikator, fb: ind.feedback),
    ];
    final perilaku = d.perilaku;
    if (d.ringkasan.feedback == 0 && perilaku.isEmpty) {
      return const AppEmptyState(title: 'Belum ada feedback', subtitle: 'Feedback diberikan atasan di e-Kinerja BKN.');
    }

    return ListView(
      padding: _listPadding(),
      children: [
        Text('Hasil Kerja', style: typography.titleSmall),
        SizedBox(height: AppSpacing.s8.h),
        if (hasil.isEmpty && d.feedbackLain.isEmpty) Text('Belum ada feedback hasil kerja.', style: muted),
        for (final h in hasil)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.s8.h),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h.rhk ?? '-', style: typography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                  Text(h.ind ?? '-', style: muted),
                  for (final f in h.fb) _FeedbackBubble(text: f),
                ],
              ),
            ),
          ),
        for (final f in d.feedbackLain) _FeedbackBubble(text: f),
        SizedBox(height: AppSpacing.s12.h),
        Text('Perilaku Kerja', style: typography.titleSmall),
        SizedBox(height: AppSpacing.s8.h),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < perilaku.length; i++) ...[
                if (i > 0) Divider(height: 1, color: colors.outline.withValues(alpha: 0.2)),
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                    childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.s12, 0, AppSpacing.s12, AppSpacing.s12),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    title: Text(perilaku[i].perilaku ?? '-', style: typography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      perilaku[i].feedback.isEmpty ? 'Belum ada feedback' : perilaku[i].feedback.join('  '),
                      style: perilaku[i].feedback.isEmpty ? muted : typography.bodyMedium,
                    ),
                    children: [
                      for (final t in perilaku[i].detil) Text('• $t', style: typography.bodySmall),
                      if ((perilaku[i].ekspektasi ?? '').trim().isNotEmpty) ...[
                        SizedBox(height: AppSpacing.s8.h),
                        Text('Ekspektasi khusus pimpinan', style: muted),
                        Text(perilaku[i].ekspektasi!, style: typography.bodySmall),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FeedbackBubble extends StatelessWidget {
  const _FeedbackBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    return Container(
      margin: EdgeInsets.only(top: AppSpacing.s8.h),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s8),
      decoration: BoxDecoration(color: colors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.format_quote_rounded, size: 16, color: colors.primary),
          SizedBox(width: AppSpacing.s8.w),
          Expanded(child: Text(text, style: typography.bodyMedium)),
        ],
      ),
    );
  }
}

class _EvidenTab extends StatelessWidget {
  const _EvidenTab({required this.d});
  final PenilaianDetail d;

  @override
  Widget build(BuildContext context) {
    if (d.eviden.isEmpty) {
      return const AppEmptyState(title: 'Belum ada eviden', subtitle: 'Bukti dukung diunggah di e-Kinerja BKN.');
    }
    return ListView(
      padding: _listPadding(),
      children: [
        for (final e in d.eviden)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.s8.h),
            child: AppCard(
              child: _EvidenLink(label: e.label ?? 'Bukti dukung', url: e.url),
            ),
          ),
      ],
    );
  }
}

class _EvidenLink extends StatelessWidget {
  const _EvidenLink({required this.label, required this.url});
  final String label;
  final String? url;

  Future<void> _open() async {
    final uri = Uri.tryParse(url ?? '');
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      AppFeedback.showSnackbar(title: 'Eviden', message: 'Tautan tidak dapat dibuka.', type: FeedbackType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final enabled = url != null;
    return InkWell(
      onTap: enabled ? _open : null,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Row(
          children: [
            Icon(Icons.attach_file_rounded, size: 16, color: enabled ? colors.primary : colors.onSurface.withValues(alpha: 0.5)),
            SizedBox(width: AppSpacing.s4.w),
            Expanded(
              child: Text(
                label,
                style: typography.bodySmall.copyWith(
                  color: enabled ? colors.primary : colors.onSurface,
                  decoration: enabled ? TextDecoration.underline : null,
                ),
              ),
            ),
            if (enabled) Icon(Icons.open_in_new_rounded, size: 14, color: colors.primary),
          ],
        ),
      ),
    );
  }
}
