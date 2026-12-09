import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/organisms/app_top_app_bar.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_typography.dart';
import '../../data/models/kinerja_bkn_models.dart';
import '../widgets/skp_widgets.dart';

/// Detail satu SKP milik sendiri (cermin BKN, hanya baca).
class KinerjaSkpDetailPage extends StatelessWidget {
  const KinerjaSkpDetailPage({super.key, required this.skp});
  final KinerjaSkp skp;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final muted = typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65));
    final utama = skp.rhkUtama;
    final tambahan = skp.rhkTambahan;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppTopAppBar(title: 'Detail SKP', variant: AppTopAppBarVariant.withBack),
      body: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.s16.w, AppSpacing.s8.h, AppSpacing.s16.w, AppSpacing.s32.h),
        children: [
          _Header(skp: skp),
          SizedBox(height: AppSpacing.s12.h),
          if (skp.atasanNama != null || skp.atasanNip != null) ...[
            AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: colors.primary.withValues(alpha: 0.12),
                    child: Icon(Icons.person_outline_rounded, color: colors.primary, size: 20),
                  ),
                  SizedBox(width: AppSpacing.s12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pejabat Penilai', style: muted),
                        Text(skp.atasanNama ?? '-', style: typography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                        if (skp.atasanNip != null) Text('NIP ${skp.atasanNip}', style: muted),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.s12.h),
          ],
          if (!skp.hasDetail)
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: colors.warning),
                  SizedBox(width: AppSpacing.s12.w),
                  Expanded(
                    child: Text(
                      'Detail SKP belum ditarik dari BKN. Kembali ke halaman SKP Saya dan tekan "Tarik SKP dari BKN".',
                      style: typography.bodySmall,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            _SectionTitle(title: 'Hasil Kerja Utama', count: utama.length),
            if (utama.isEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.s12.h),
                child: Text('Tidak ada.', style: muted),
              ),
            for (var i = 0; i < utama.length; i++) _RhkCard(rhk: utama[i], number: i + 1),
            if (tambahan.isNotEmpty) ...[
              _SectionTitle(title: 'Hasil Kerja Tambahan', count: tambahan.length),
              for (var i = 0; i < tambahan.length; i++) _RhkCard(rhk: tambahan[i], number: i + 1),
            ],
            if (skp.perilaku.isNotEmpty) ...[
              _SectionTitle(title: 'Perilaku Kerja', count: skp.perilaku.length),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < skp.perilaku.length; i++) ...[
                      if (i > 0) Divider(height: 1, color: colors.outline.withValues(alpha: 0.2)),
                      _PerilakuTile(p: skp.perilaku[i]),
                    ],
                  ],
                ),
              ),
            ],
          ],
          SizedBox(height: AppSpacing.s16.h),
          Text('Data hanya-baca. SKP diisi dan dikelola di e-Kinerja BKN.', textAlign: TextAlign.center, style: muted),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.skp});
  final KinerjaSkp skp;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final muted = typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65));

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text('SKP ${skp.tahun}', style: typography.titleMedium)),
              SkpStatusBadge(skp: skp),
            ],
          ),
          SizedBox(height: AppSpacing.s4.h),
          Row(
            children: [
              Icon(Icons.date_range_rounded, size: 16, color: colors.onSurface.withValues(alpha: 0.65)),
              SizedBox(width: AppSpacing.s4.w),
              Expanded(child: Text(skpPeriodeLabel(skp), style: muted)),
            ],
          ),
          if (skp.jabatan != null) ...[
            SizedBox(height: AppSpacing.s12.h),
            Text('Jabatan', style: muted),
            Text(skp.jabatan!, style: typography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
          ],
          SizedBox(height: AppSpacing.s12.h),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s4,
            children: [
              if (skp.modelSkp != null && skp.modelSkp!.trim().isNotEmpty)
                SkpPill(label: 'Model ${skp.modelSkp}', color: colors.primary, icon: Icons.category_outlined),
              SkpPill(label: '${skp.rhks.length} RHK', color: colors.primary, icon: Icons.flag_outlined),
              SkpPill(label: '${skp.indikatorCount} indikator', color: colors.primary, icon: Icons.track_changes_rounded),
              if (skp.kinerjaHarianAktif != null)
                SkpPill(
                  label: skp.kinerjaHarianAktif! ? 'Kinerja harian aktif' : 'Kinerja harian nonaktif',
                  color: skp.kinerjaHarianAktif! ? colors.success : colors.onSurface.withValues(alpha: 0.6),
                  icon: Icons.edit_calendar_outlined,
                ),
            ],
          ),
          if (skp.detailSyncedAt != null) ...[
            SizedBox(height: AppSpacing.s12.h),
            Text('Diperbarui dari BKN: ${skpDateTimeLabel(skp.detailSyncedAt!)}', style: muted),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.count});
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.s8.h, bottom: AppSpacing.s8.h),
      child: Row(
        children: [
          Text(title, style: typography.titleSmall),
          SizedBox(width: AppSpacing.s8.w),
          SkpPill(label: '$count', color: colors.onSurface.withValues(alpha: 0.6)),
        ],
      ),
    );
  }
}

class _RhkCard extends StatelessWidget {
  const _RhkCard({required this.rhk, required this.number});
  final SkpRhk rhk;
  final int number;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.s12.h),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: colors.primary,
                  child: Text(
                    '$number',
                    style: typography.labelSmall.copyWith(color: colors.onPrimary, fontWeight: FontWeight.w700),
                  ),
                ),
                SizedBox(width: AppSpacing.s8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rhk.rhk ?? '-', style: typography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      if (rhk.rhkAtasan != null) ...[
                        SizedBox(height: AppSpacing.s4.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.call_split_rounded, size: 14, color: colors.secondary),
                            SizedBox(width: AppSpacing.s4.w),
                            Expanded(
                              child: Text(
                                'Mendukung RHK atasan: ${rhk.rhkAtasan}',
                                style: typography.bodySmall.copyWith(color: colors.onSurface.withValues(alpha: 0.7)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (rhk.indikators.isNotEmpty) ...[
              SizedBox(height: AppSpacing.s8.h),
              Divider(height: 1, color: colors.outline.withValues(alpha: 0.2)),
              for (final i in rhk.indikators)
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.s8.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.subdirectory_arrow_right_rounded, size: 16, color: colors.onSurface.withValues(alpha: 0.5)),
                      ),
                      SizedBox(width: AppSpacing.s4.w),
                      Expanded(child: Text(i.indikator ?? '-', style: typography.bodySmall)),
                      if (i.targetLabel != null) ...[
                        SizedBox(width: AppSpacing.s8.w),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 120.w),
                          child: SkpPill(label: i.targetLabel!, color: colors.primary),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PerilakuTile extends StatelessWidget {
  const _PerilakuTile({required this.p});
  final SkpPerilaku p;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final ekspektasi = p.ekspektasi?.trim();

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
        childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.s12, 0, AppSpacing.s12, AppSpacing.s12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(p.perilaku ?? p.kode ?? '-', style: typography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
        children: [
          for (final t in p.detil)
            Padding(
              padding: EdgeInsets.only(bottom: 2.h),
              child: Text('• $t', style: typography.bodySmall),
            ),
          if (p.detil.isNotEmpty) SizedBox(height: AppSpacing.s8.h),
          Text('Ekspektasi khusus pimpinan', style: typography.labelSmall.copyWith(color: colors.onSurface.withValues(alpha: 0.65))),
          SizedBox(height: AppSpacing.s4.h),
          Text(ekspektasi == null || ekspektasi.isEmpty ? 'Belum diisi.' : ekspektasi, style: typography.bodySmall),
        ],
      ),
    );
  }
}
