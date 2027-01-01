import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_start_pack/common/app_update/model/app_update_status.dart';
import 'package:flutter_start_pack/common/app_update/provider/app_update_provider.dart';
import 'package:flutter_start_pack/common/const/colors.dart';
import 'package:flutter_start_pack/common/theme/app_colors.dart';

/// 강제 업데이트 화면
/// appUpdateProvider 가 AppUpdateRequired 이면 RouterGuard 가 이 화면으로 보내고, 다른 화면으로는 갈 수 없다.
/// 스토어에서 업데이트하면 앱이 새로 실행되므로 이 화면을 벗어나는 처리는 따로 없다.
class ForceUpdateScreen extends ConsumerWidget {
  static String get routeName => 'update';

  const ForceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(appUpdateProvider);
    final colors = context.colors;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                const Icon(Icons.system_update_rounded, size: 80, color: AppColor.Primary),
                const SizedBox(height: 24),
                Text(
                  '업데이트가 필요해요',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: colors.textPrimary),
                ),
                const SizedBox(height: 12),
                Text(
                  '지금 버전은 더 이상 사용할 수 없어요.\n스토어에서 최신 버전으로 업데이트해 주세요.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, height: 1.5, color: colors.textSecondary),
                ),
                if (status is AppUpdateRequired) ...[
                  const SizedBox(height: 16),
                  Text(
                    '현재 버전 ${status.currentVersion} · 필요한 버전 ${status.info.minVersion} 이상',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: colors.textTertiary),
                  ),
                ],
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => ref.read(appUpdateProvider.notifier).openStore(),
                    child: Text('업데이트'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
