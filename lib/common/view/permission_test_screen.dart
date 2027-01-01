import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:flutter_start_pack/common/layout/default_layout.dart';
import 'package:flutter_start_pack/common/permission/app_permission.dart';
import 'package:flutter_start_pack/common/permission/permission_request.dart';
import 'package:flutter_start_pack/common/permission/permission_service.dart';
import 'package:flutter_start_pack/common/theme/app_colors.dart';

/// 권한 테스트 화면 (마이 탭 → 권한 테스트)
/// 각 권한의 현재 상태를 보여주고, 누르면 requestAppPermission 흐름을 실행한다.
/// 설정 화면에서 권한을 바꾸고 돌아오면 상태를 다시 읽는다.
class PermissionTestScreen extends ConsumerStatefulWidget {
  static String get routeName => 'permissionTest';

  const PermissionTestScreen({super.key});

  @override
  ConsumerState<PermissionTestScreen> createState() => _PermissionTestScreenState();
}

class _PermissionTestScreenState extends ConsumerState<PermissionTestScreen> with WidgetsBindingObserver {
  final Map<AppPermission, PermissionStatus> _statuses = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatuses();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 설정 앱에서 돌아오면 상태 새로 읽기
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadStatuses();
  }

  Future<void> _loadStatuses() async {
    final service = ref.read(permissionServiceProvider);
    for (final appPermission in AppPermission.values) {
      final status = await service.status(appPermission.permission);
      if (!mounted) return;
      setState(() => _statuses[appPermission] = status);
    }
  }

  Future<void> _request(AppPermission appPermission) async {
    await requestAppPermission(
      context,
      ref,
      appPermission,
      rationale: '권한 요청 흐름을 확인하기 위해 ${appPermission.label} 권한을 요청해요.',
    );
    await _loadStatuses();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DefaultLayout(
      title: '권한 테스트',
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text('항목을 누르면 공통 권한 요청 흐름(설명 → OS 팝업 → 설정 안내)이 실행돼요.', style: TextStyle(color: colors.textSecondary)),
          ),
          for (final appPermission in AppPermission.values) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: Icon(appPermission.icon),
              title: Text(appPermission.label),
              trailing: Text(
                _statusLabel(_statuses[appPermission]),
                style: TextStyle(
                  color: _statuses[appPermission]?.isGranted == true ? colors.navSelected : colors.textTertiary,
                ),
              ),
              onTap: () => _request(appPermission),
            ),
            const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  String _statusLabel(PermissionStatus? status) => switch (status) {
    null => '',
    PermissionStatus.granted => '허용됨',
    PermissionStatus.denied => '허용 안 됨',
    PermissionStatus.permanentlyDenied => '설정에서 꺼짐',
    PermissionStatus.restricted => '기기에서 제한됨',
    PermissionStatus.limited => '일부 허용',
    PermissionStatus.provisional => '임시 허용',
  };
}
