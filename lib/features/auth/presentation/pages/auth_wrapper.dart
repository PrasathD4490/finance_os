import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../app.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../services/mpin_service.dart';
import 'login_page.dart';
import 'mpin_page.dart';
import 'splash_gate.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final mpin = MpinService.instance;

    return SplashGate(
      child: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: AppColors.ink,
              body: Center(
                child: CircularProgressIndicator(color: AppColors.brass),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const LoginPage();
          }

          return AnimatedBuilder(
            animation: mpin,
            builder: (context, _) {
              if (mpin.needsUnlock) {
                return const MpinPage(mode: MpinMode.unlock);
              }
              return const FinanceOSHome();
            },
          );
        },
      ),
    );
  }
}
