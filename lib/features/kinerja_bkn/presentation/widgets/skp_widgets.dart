import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radius.dart';
import '../../../../design_system/tokens/app_typography.dart';
import '../../data/models/kinerja_bkn_models.dart';

final _day = DateFormat('d MMM yyyy', 'id_ID');
final _dateTime = DateFormat('d MMM yyyy, HH:mm', 'id_ID');

String _fmt(String? iso) {
  final d = DateTime.tryParse(iso ?? '');
  return d == null ? '-' : _day.format(d);
}

/// "1 Jan 2026 – 31 Des 2026".
String skpPeriodeLabel(KinerjaSkp s) => '${_fmt(s.periodeAwal)} – ${_fmt(s.periodeAkhir)}';

String skpDateTimeLabel(DateTime d) => _dateTime.format(d);

/// Badge status SKP berwarna.
class SkpStatusBadge extends StatelessWidget {
  const SkpStatusBadge({super.key, required this.skp});
  final KinerjaSkp skp;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final typography = Theme.of(context).extension<AppTypography>()!;
    final color = switch (skp.statusKind) {
      SkpStatusKind.approved => colors.success,
      SkpStatusKind.missing => colors.error,
      SkpStatusKind.draft => colors.onSurface.withValues(alpha: 0.6),
      SkpStatusKind.other => colors.warning,
    };
    return SkpPill(label: skp.statusLabel, color: color, style: typography.labelSmall);
  }
}

/// Label kecil berbentuk pil dengan latar transparan dari [color].
class SkpPill extends StatelessWidget {
  const SkpPill({super.key, required this.label, required this.color, this.style, this.icon});
  final String label;
  final Color color;
  final TextStyle? style;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).extension<AppTypography>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.circular)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: color), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              style: (style ?? typography.labelSmall).copyWith(color: color, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
