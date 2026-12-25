import 'package:flutter/material.dart';
import 'database/app_database.dart';
import 'models/app_user.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.database;
  runApp(const HudaBeautyApp());
}

class HudaBeautyApp extends StatefulWidget {
  const HudaBeautyApp({super.key});
  @override State<HudaBeautyApp> createState() => _HudaBeautyAppState();
}

class _HudaBeautyAppState extends State<HudaBeautyApp> {
  AppUser? user;
  final navigatorKey = GlobalKey<NavigatorState>();
  void onLogin(AppUser value) => setState(() => user = value);
  void onLogout() {
    // Close any screen pushed on top (e.g. the admin opening the shop or the dashboard).
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
    setState(() => user = null);
  }
  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: navigatorKey,
    debugShowCheckedModeBanner:false, title:'Huda Beauty',
    theme: ThemeData(useMaterial3:true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffb76e79), surface: const Color(0xfffffaf8)), scaffoldBackgroundColor: const Color(0xfffffaf8), fontFamily:'Arial'),
    home: LoginScreen(onLogin:onLogin, user:user, onLogout:onLogout),
  );
}
