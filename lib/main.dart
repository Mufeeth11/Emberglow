import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/attendance_provider.dart';
import 'providers/notices_provider.dart';
import 'providers/role_provider.dart';
import 'router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final attendanceProvider = AttendanceProvider();
  await attendanceProvider.loadSavedAttendance();

  runApp(
    HiSkoolApp(
      attendanceProvider: attendanceProvider,
    ),
  );
}

/// Root widget configuring state providers, Material 3 theme, and GoRouter.
class HiSkoolApp extends StatefulWidget {
  const HiSkoolApp({
    super.key,
    this.attendanceProvider,
    this.noticesProvider,
    this.roleProvider,
  });

  final AttendanceProvider? attendanceProvider;
  final NoticesProvider? noticesProvider;
  final RoleProvider? roleProvider;

  @override
  State<HiSkoolApp> createState() => _HiSkoolAppState();
}

class _HiSkoolAppState extends State<HiSkoolApp> {
  late final AttendanceProvider _attendanceProvider;
  late final NoticesProvider _noticesProvider;
  late final RoleProvider _roleProvider;
  late final GoRouter _router;

  late final bool _ownsAttendance;
  late final bool _ownsNotices;
  late final bool _ownsRole;

  @override
  void initState() {
    super.initState();
    _ownsAttendance = widget.attendanceProvider == null;
    _ownsNotices = widget.noticesProvider == null;
    _ownsRole = widget.roleProvider == null;

    _attendanceProvider = widget.attendanceProvider ?? AttendanceProvider();
    _noticesProvider = widget.noticesProvider ?? NoticesProvider();
    _roleProvider = widget.roleProvider ?? RoleProvider();
    _router = createAppRouter(roleProvider: _roleProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsAttendance) {
      _attendanceProvider.dispose();
    }
    if (_ownsNotices) {
      _noticesProvider.dispose();
    }
    if (_ownsRole) {
      _roleProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<AttendanceProvider>.value(
          value: _attendanceProvider,
        ),
        ChangeNotifierProvider<NoticesProvider>.value(
          value: _noticesProvider,
        ),
        ChangeNotifierProvider<RoleProvider>.value(
          value: _roleProvider,
        ),
      ],
      child: MaterialApp.router(
        title: 'HiSkool',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1D4ED8),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        ),
        routerConfig: _router,
      ),
    );
  }
}
