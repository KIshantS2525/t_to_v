import 'package:flutter/material.dart';
import 'package:email_otp/email_otp.dart';
import 'intro_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'welcome_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  EmailOTP.config(
    appName: 'Text-2-Video',
    otpType: OTPType.numeric,
    emailTheme: EmailTheme.v3,
  );
  EmailOTP.setSMTP(
    host: 'smtp.gmail.com',
    emailPort: EmailPort.port587,
    secureType: SecureType.tls,
    username: 'm.p.m.p.t2v@gmail.com',
    password: 'sbxncrbuxmipmpfe', 
  );
  final user = FirebaseAuth.instance.currentUser;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Text-2-Video',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.softPurple,
          onPrimary: Colors.white,
          secondary: AppColors.skyBlue,
          onSecondary: Colors.white,
          background: AppColors.offWhite,
          onBackground: AppColors.charcoal,
          surface: AppColors.lightLavender,
          onSurface: AppColors.charcoal,
          error: Colors.red,
          onError: Colors.white,
        ),
        useMaterial3: true,
        fontFamily: 'SansSerif',
      ),
      home: StreamBuilder<User?>(
  stream: FirebaseAuth.instance.authStateChanges(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (snapshot.hasData) {
      final user = snapshot.data!;
      return WelcomeScreen(username: user.displayName ?? user.email ?? 'User');

    } else {
      return const IntroPage();
    }
  },
),

    );
  }
}
class AppColors {
  static const periwinkle = Color(0xFF99A4FF);
  static const deepNavy = Color(0xFF1D2266);
  static const deepNavy2 = Color(0xFF3D44B3);
  static const softPurple = Color(0xFF858DF8);
  static const lightLavender = Color(0xFFC0ACC6);
  static const skyBlue = Color(0xFF3699B8);
  static const oceanBlue = Color(0xFF3742BF);
  static const warmBeige = Color(0xFFF5F3CE);
  static const goldenTan = Color(0xFFC08352);
  static const offWhite = Color(0xFFF0F0F0);
  static const offWhite2 = Color(0xFFDAD4F9);
  static const charcoal = Color(0xFF31302E);
  static const lightSilver = Color(0xFFDAD9D7);
}
