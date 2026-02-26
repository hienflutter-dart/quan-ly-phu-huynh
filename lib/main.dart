import 'dart:io';

import 'package:bai_2/screens/ChildTabsPage.dart';
import 'package:bai_2/services/controllers/msg_login_service.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:media_kit/media_kit.dart';        // media_kit

import 'screens/login_phuhuynh_page/login_phuhuynh.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  final auth = AuthProvider();
  await auth.restoreSession();
  runApp(
    ChangeNotifierProvider<AuthProvider>.value(
      value: auth, // ✅ dùng đúng instance đã restore
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final info = await collectDeviceInfo();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      // 👇 App vừa thoát, hoặc bị kill
      if (auth.profile != null) {
        try {
          await MsgLoginService.update(
            tenTaiKhoan: auth.profile?['ten_tai_khoan'] ?? '',
            stateMsg: "Close App OR Pause App",
            infoDevice: info,
          );
        } catch (_) {}
      }
    }

    if (state == AppLifecycleState.resumed) {
      // 👇 App quay lại foreground
      if (auth.profile != null) {
        try {
          await MsgLoginService.insert(
            idPhuHuynh: auth.profile?['id_phu_huynh'] as int?,
            tenTaiKhoan: auth.profile?['ten_tai_khoan'] ?? '',
            infoDevice: info,
            stateMsg: "Open App",
          );
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Phụ huynh',
          home: auth.isLoggedIn()
              ? ChildTabsPage(
            initial: ChildBrief(
              idTreEm: auth.treEmIds.first,
              idLop: auth.lopByTre[auth.treEmIds.first]!,
            ),
            allChildren: [
              for (final id in auth.treEmIds)
                ChildBrief(idTreEm: id, idLop: auth.lopByTre[id]!)
            ],
          )
              : const LoginParentPage(),
        );
      },
    );
  }
}

Future<String> collectDeviceInfo() async {
  try {
    final plugin = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final a = await plugin.androidInfo;
      return '${a.model} (Android ${a.version.release}, SDK ${a.version.sdkInt}, Build ${a.id})';
    } else if (Platform.isIOS) {
      final i = await plugin.iosInfo;
      return '${i.utsname.machine} (iOS ${i.systemVersion})';
    }
  } catch (e) {
    debugPrint("Device info error: $e");
  }
  return 'FlutterApp';
}