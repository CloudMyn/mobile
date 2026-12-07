import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/network/session_manager.dart';
import '../../../../../design_system/components/molecules/app_empty_state.dart';
import '../../../../kinerja_bkn/presentation/pages/kinerja_bkn_page.dart';

class ActivityTab extends StatelessWidget {
  const ActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = Get.find<SessionManager>().currentUser.value;
      // Kinerja BKN adalah data pribadi berdasarkan NIP; akun tanpa NIP tidak punya data.
      if (user != null && !user.hasNipLinked) {
        return const SafeArea(
          child: AppEmptyState(
            icon: Icons.badge_outlined,
            title: 'Akun belum terhubung ke NIP',
            subtitle:
                'Kinerja e-Kinerja BKN ditampilkan berdasarkan NIP. Hubungi admin kepegawaian untuk melengkapi NIP Anda.',
          ),
        );
      }
      return const KinerjaBknPage();
    });
  }
}
