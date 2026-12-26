import 'package:flutter/material.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/main_shell.dart';
import 'state/vaulta_store.dart';
import 'theme/app_theme.dart';

class VaultaApp extends StatelessWidget {
  final VaultaStore store;

  const VaultaApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return VaultaScope(
      store: store,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          return MaterialApp(
            title: 'Vaulta',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: store.themeMode,
            home: !store.initialized
                ? const _SplashScreen()
                : store.isLoggedIn
                    ? const MainShell()
                    : const AuthScreen(),
          );
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryNavy,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.shield_rounded,
                color: Colors.white,
                size: 44,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Vaulta',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}
