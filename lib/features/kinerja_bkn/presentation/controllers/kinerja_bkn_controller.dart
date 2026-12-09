import 'package:get/get.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/session_manager.dart';
import '../../../../design_system/components/app_feedback.dart';
import '../../data/models/kinerja_bkn_models.dart';
import '../../data/services/kinerja_bkn_service.dart';

String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

String errorText(Object e) {
  if (e is ApiException) return e.message;
  if (e is NetworkException) return e.message;
  return '$e';
}

/// Kinerja satu bulan milik sendiri (`userId` null) atau milik bawahan.
class KinerjaBknController extends GetxController {
  KinerjaBknController({required KinerjaBknService service, this.userId}) : _service = service;

  final KinerjaBknService _service;
  final int? userId;

  final month = DateTime(DateTime.now().year, DateTime.now().month).obs;
  final data = Rxn<KinerjaBulan>();
  final loading = false.obs;
  final refreshing = false.obs;
  final error = RxnString();

  /// Apakah pengguna punya bawahan (menentukan tampilnya menu Kinerja Bawahan).
  final hasBawahan = false.obs;

  bool get isMine => userId == null;
  bool get isCurrentMonth {
    final now = DateTime.now();
    return month.value.year == now.year && month.value.month == now.month;
  }

  @override
  void onInit() {
    super.onInit();
    load();
    if (isMine) {
      // Konteks dari /auth/me bila ada; kalau tidak (respons lama), periksa lewat endpoint bawahan.
      final known = Get.isRegistered<SessionManager>() ? Get.find<SessionManager>().currentUser.value?.access?.hasSubordinates : null;
      if (known != null) {
        hasBawahan.value = known;
      } else {
        _probeBawahan();
      }
    }
  }

  Future<void> _probeBawahan() async {
    try {
      hasBawahan.value = (await _service.fetchSubordinates(monthKey(month.value))).isNotEmpty;
    } catch (_) {
      hasBawahan.value = false; // 403 = bukan atasan
    }
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      final key = monthKey(month.value);
      data.value = isMine ? await _service.fetchMe(key) : await _service.fetchUser(userId!, key);
    } catch (e) {
      error.value = errorText(e);
    } finally {
      loading.value = false;
    }
  }

  Future<void> shiftMonth(int delta) async {
    final next = DateTime(month.value.year, month.value.month + delta);
    final now = DateTime.now();
    if (next.isAfter(DateTime(now.year, now.month))) return;
    month.value = next;
    await load();
  }

  /// Sedang menarik satu bulan dari BKN.
  final syncingMonth = false.obs;

  /// Tanggal (`yyyy-MM-dd`) yang sedang ditarik dari BKN.
  final syncingDays = <String>{}.obs;

  static String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool canSyncDay(DateTime d) {
    final today = DateTime.now();
    return isMine && !DateTime(d.year, d.month, d.day).isAfter(DateTime(today.year, today.month, today.day));
  }

  /// Tarik langsung bulan yang sedang dilihat dari BKN, lalu muat ulang.
  Future<void> syncMonth() async {
    if (!isMine || syncingMonth.value) return;
    syncingMonth.value = true;
    try {
      final r = await _service.syncMe(month: monthKey(month.value));
      _report(r, 'Sinkron ${monthKey(month.value)}');
      await load();
    } catch (e) {
      _reportError(e);
    } finally {
      syncingMonth.value = false;
    }
  }

  /// Tarik langsung satu tanggal dari BKN, lalu muat ulang.
  Future<void> syncDay(DateTime d) async {
    final key = dayKey(d);
    if (!canSyncDay(d) || syncingDays.contains(key) || syncingMonth.value) return;
    syncingDays.add(key);
    try {
      final r = await _service.syncMe(date: key);
      _report(r, 'Sinkron ${d.day}/${d.month}');
      await load();
    } catch (e) {
      _reportError(e);
    } finally {
      syncingDays.remove(key);
    }
  }

  void _report(KinerjaSyncResult r, String title) {
    if (!r.allOk) {
      AppFeedback.showSnackbar(
        title: title,
        message: '${r.synced} dari ${r.dates} tanggal berhasil. Gagal: ${r.failedDates.join(', ')}.',
        type: FeedbackType.warning,
      );
      return;
    }
    AppFeedback.showSnackbar(
      title: title,
      message: r.changes == 0
          ? 'Data sudah terbaru (${r.dates} tanggal diperiksa).'
          : '${r.inserted} baru, ${r.updated} diubah, ${r.deleted} dihapus dari ${r.dates} tanggal.',
      type: FeedbackType.success,
    );
  }

  void _reportError(Object e) {
    final tooOften = e is ApiException && e.statusCode == 429;
    AppFeedback.showSnackbar(
      title: tooOften ? 'Terlalu sering' : 'Gagal menarik data BKN',
      message: errorText(e),
      type: tooOften ? FeedbackType.warning : FeedbackType.error,
    );
  }

  /// Tarik ulang dari BKN lalu muat ulang. Hanya untuk data sendiri; dibatasi server 1× per 5 menit.
  Future<void> pullRefresh() async {
    if (!isMine) return load();
    refreshing.value = true;
    try {
      if (isCurrentMonth) await _service.refreshMe();
    } on ApiException catch (e) {
      if (e.statusCode == 429) {
        AppFeedback.showSnackbar(
          title: 'Terlalu sering',
          message: 'Penarikan ulang hanya dapat dilakukan sekali per 5 menit. Coba lagi nanti.',
          type: FeedbackType.warning,
        );
      } else {
        AppFeedback.showSnackbar(title: 'Gagal menarik data BKN', message: e.message, type: FeedbackType.error);
      }
    } catch (e) {
      AppFeedback.showSnackbar(title: 'Gagal menarik data BKN', message: errorText(e), type: FeedbackType.error);
    } finally {
      refreshing.value = false;
    }
    await load();
  }
}

/// Daftar kinerja bawahan per bulan (hanya baca).
class KinerjaBawahanBknController extends GetxController {
  KinerjaBawahanBknController({required KinerjaBknService service}) : _service = service;
  final KinerjaBknService _service;

  final month = DateTime(DateTime.now().year, DateTime.now().month).obs;
  final items = <KinerjaBawahan>[].obs;
  final loading = false.obs;
  final error = RxnString();
  final query = ''.obs;

  List<KinerjaBawahan> get filtered {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((e) => e.name.toLowerCase().contains(q) || (e.nip ?? '').contains(q)).toList();
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      items.assignAll(await _service.fetchSubordinates(monthKey(month.value)));
    } catch (e) {
      error.value = errorText(e);
    } finally {
      loading.value = false;
    }
  }

  Future<void> shiftMonth(int delta) async {
    final next = DateTime(month.value.year, month.value.month + delta);
    final now = DateTime.now();
    if (next.isAfter(DateTime(now.year, now.month))) return;
    month.value = next;
    await load();
  }
}

class KinerjaSkpController extends GetxController {
  KinerjaSkpController({required KinerjaBknService service, this.userId}) : _service = service;
  final KinerjaBknService _service;

  /// null = SKP sendiri; selain itu SKP pegawai lain (atasan/admin), hanya baca.
  final int? userId;

  final year = DateTime.now().year.obs;
  final items = <KinerjaSkp>[].obs;
  final loading = false.obs;
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      items.assignAll(await _service.fetchSkp(year.value, userId: userId));
    } catch (e) {
      error.value = errorText(e);
    } finally {
      loading.value = false;
    }
  }

  Future<void> shiftYear(int delta) async {
    year.value += delta;
    await load();
  }

  final syncing = false.obs;

  /// Tarik ulang SKP tahun terpilih dari BKN, lalu muat ulang.
  Future<void> sync() async {
    if (syncing.value) return;
    syncing.value = true;
    try {
      final msg = await _service.syncSkp(year.value);
      AppFeedback.showSnackbar(title: 'Sinkron SKP', message: msg, type: FeedbackType.success);
      await load();
    } catch (e) {
      final tooOften = e is ApiException && e.statusCode == 429;
      AppFeedback.showSnackbar(
        title: tooOften ? 'Terlalu sering' : 'Gagal menarik SKP',
        message: errorText(e),
        type: tooOften ? FeedbackType.warning : FeedbackType.error,
      );
    } finally {
      syncing.value = false;
    }
  }
}

/// Daftar laporan hasil penilaian per periode (sendiri atau pegawai lain).
class KinerjaPenilaianController extends GetxController {
  KinerjaPenilaianController({required KinerjaBknService service, this.userId}) : _service = service;
  final KinerjaBknService _service;
  final int? userId;

  final year = DateTime.now().year.obs;
  final items = <PenilaianItem>[].obs;
  final loading = false.obs;
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      items.assignAll(await _service.fetchPenilaian(year.value, userId: userId));
    } catch (e) {
      error.value = errorText(e);
    } finally {
      loading.value = false;
    }
  }

  Future<void> shiftYear(int delta) async {
    year.value += delta;
    await load();
  }
}

/// Rincian satu laporan penilaian (SKP × periode).
class KinerjaPenilaianDetailController extends GetxController {
  KinerjaPenilaianDetailController({required KinerjaBknService service, required this.skpId, required this.periodeId, this.userId})
    : _service = service;
  final KinerjaBknService _service;
  final String skpId;
  final String periodeId;
  final int? userId;

  final detail = Rxn<PenilaianDetail>();
  final loading = false.obs;
  final refreshing = false.obs;
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      detail.value = await _service.fetchPenilaianDetail(skpId, periodeId, userId: userId);
    } catch (e) {
      error.value = errorText(e);
    } finally {
      loading.value = false;
    }
  }

  /// Paksa tarik ulang rincian dari BKN.
  Future<void> refreshFromBkn() async {
    if (refreshing.value) return;
    refreshing.value = true;
    try {
      detail.value = await _service.fetchPenilaianDetail(skpId, periodeId, userId: userId, refresh: true);
      final d = detail.value!;
      AppFeedback.showSnackbar(
        title: 'Laporan penilaian',
        message: d.stale ? (d.message ?? 'BKN belum dapat dihubungi; menampilkan data terakhir.') : 'Data terbaru dari BKN sudah dimuat.',
        type: d.stale ? FeedbackType.warning : FeedbackType.success,
      );
    } catch (e) {
      final tooOften = e is ApiException && e.statusCode == 429;
      AppFeedback.showSnackbar(
        title: tooOften ? 'Terlalu sering' : 'Gagal menarik dari BKN',
        message: errorText(e),
        type: tooOften ? FeedbackType.warning : FeedbackType.error,
      );
    } finally {
      refreshing.value = false;
    }
  }
}
