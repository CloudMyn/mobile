import 'tpp_models.dart';

/// Model untuk response GET /mobile/statistik
class StatistikModel {
  const StatistikModel({
    required this.period,
    this.tpp,
    required this.attendance,
    required this.leaveBalances,
    required this.recentSubmissions,
  });

  final StatistikPeriod period;
  final TppSummary? tpp;
  final StatistikAttendance attendance;
  final List<StatistikLeaveBalance> leaveBalances;
  final List<StatistikRecentSubmission> recentSubmissions;

  factory StatistikModel.fromJson(Map<String, dynamic> json) {
    return StatistikModel(
      period: StatistikPeriod.fromJson(json['period'] as Map<String, dynamic>),
      tpp: json['tpp'] != null
          ? TppSummary.fromJson(json['tpp'] as Map<String, dynamic>)
          : null,
      attendance: StatistikAttendance.fromJson(
          json['attendance'] as Map<String, dynamic>),
      leaveBalances: (json['leave_balances'] as List<dynamic>? ?? [])
          .map((e) =>
              StatistikLeaveBalance.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentSubmissions: (json['recent_submissions'] as List<dynamic>? ?? [])
          .map((e) =>
              StatistikRecentSubmission.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class StatistikPeriod {
  const StatistikPeriod({
    required this.month,
    required this.year,
    required this.label,
  });

  final int month;
  final int year;
  final String label; // "Mei 2026"

  factory StatistikPeriod.fromJson(Map<String, dynamic> json) {
    return StatistikPeriod(
      month: json['month'] as int,
      year: json['year'] as int,
      label: json['label'] as String? ?? '',
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────

class StatistikAttendance {
  const StatistikAttendance({
    required this.totalWorkdays,
    required this.present,
    required this.absent,
    required this.leave,
    required this.sick,
    required this.permit,
    required this.totalLateMinutes,
    required this.totalEarlyLeaveMinutes,
    required this.totalWorkMinutes,
  });

  final int totalWorkdays;
  final int present;
  final int absent;
  final int leave;
  final int sick;
  final int permit;
  final int totalLateMinutes;
  final int totalEarlyLeaveMinutes;
  final int totalWorkMinutes;

  /// Izin = izin + sakit (ditampilkan sebagai satu kategori di UI)
  int get permissionTotal => permit + sick;

  /// Hari yang sudah terakumulasi (hadir + izin + cuti + alpha)
  int get accounted => present + permissionTotal + leave + absent;

  /// Persentase kehadiran (0–100)
  double get percentage =>
      totalWorkdays > 0 ? (accounted / totalWorkdays) * 100 : 0;

  /// Total jam kerja dari menit
  double get totalWorkHours => totalWorkMinutes / 60;

  factory StatistikAttendance.fromJson(Map<String, dynamic> json) {
    return StatistikAttendance(
      totalWorkdays: json['total_workdays'] as int? ?? 0,
      present: json['present'] as int? ?? 0,
      absent: json['absent'] as int? ?? 0,
      leave: json['leave'] as int? ?? 0,
      sick: json['sick'] as int? ?? 0,
      permit: json['permit'] as int? ?? 0,
      totalLateMinutes: json['total_late_minutes'] as int? ?? 0,
      totalEarlyLeaveMinutes: json['total_early_leave_minutes'] as int? ?? 0,
      totalWorkMinutes: json['total_work_minutes'] as int? ?? 0,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class StatistikLeaveBalance {
  const StatistikLeaveBalance({
    required this.id,
    required this.leaveTypeName,
    required this.leaveTypeCode,
    required this.balanceYear,
    required this.currentYearQuota,
    required this.carryForwardBalance,
    required this.additionalQuota,
    required this.usedBalance,
    required this.remainingBalance,
  });

  final int id;
  final String leaveTypeName;
  final String leaveTypeCode;
  final int balanceYear;
  final double currentYearQuota;
  final double carryForwardBalance;
  final double additionalQuota;
  final double usedBalance;
  final double remainingBalance;

  double get totalAvailable => currentYearQuota + carryForwardBalance + additionalQuota;

  factory StatistikLeaveBalance.fromJson(Map<String, dynamic> json) {
    final type = json['leave_type'] as Map<String, dynamic>? ?? {};
    return StatistikLeaveBalance(
      id: json['id'] as int,
      leaveTypeName: type['name'] as String? ?? '',
      leaveTypeCode: type['code'] as String? ?? '',
      balanceYear: json['balance_year'] as int? ?? 0,
      currentYearQuota:
          (json['current_year_quota'] as num?)?.toDouble() ?? 0,
      carryForwardBalance:
          (json['carry_forward_balance'] as num?)?.toDouble() ?? 0,
      additionalQuota: (json['additional_quota'] as num?)?.toDouble() ?? 0,
      usedBalance: (json['used_balance'] as num?)?.toDouble() ?? 0,
      remainingBalance: (json['remaining_balance'] as num?)?.toDouble() ?? 0,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class StatistikRecentSubmission {
  const StatistikRecentSubmission({
    required this.id,
    required this.typeName,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.status,
  });

  final int id;
  final String typeName;
  final String startDate; // "2026-03-10"
  final String endDate;
  final double totalDays;
  final String status;

  factory StatistikRecentSubmission.fromJson(Map<String, dynamic> json) {
    return StatistikRecentSubmission(
      id: json['id'] as int,
      typeName: json['type_name'] as String? ?? '',
      startDate: json['start_date'] as String? ?? '',
      endDate: json['end_date'] as String? ?? '',
      totalDays: (json['total_days'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? '',
    );
  }
}
