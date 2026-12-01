import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/app_state.dart';
import 'services/fcm_service.dart';
import 'theme.dart';
import 'screens/admin/admin_login_screen.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/buyer/home_screen.dart';
import 'screens/buyer/buyer_profile_screen.dart';
import 'screens/buyer/phone_auth_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final isDesktop = defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.linux;

  Widget home;
  if (isDesktop) {
    final adminUser = FirebaseAuth.instance.currentUser;
    home = adminUser != null ? const AdminShell() : const AdminLoginScreen();
  } else {
    if (!isDesktop) FcmService.registerBackgroundHandler();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      home = const PhoneAuthScreen();
    } else {
      final hasName =
          user.displayName != null && user.displayName!.isNotEmpty;
      if (!hasName) {
        home = const BuyerProfileScreen();
      } else {
        // Refresh FCM token registration in case the token rotated.
        FcmService.init(user.uid);
        home = const HomeScreen();
      }
    }
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: PineappleApp(home: home),
    ),
  );
}

class PineappleApp extends StatelessWidget {
  final Widget home;
  const PineappleApp({super.key, required this.home});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FreshPine',
      theme: AppTheme.theme(),
      debugShowCheckedModeBanner: false,
      home: home,
    );
  }
}
