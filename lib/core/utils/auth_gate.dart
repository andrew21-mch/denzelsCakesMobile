import 'package:flutter/material.dart';

import '../../features/auth/data/auth_repository.dart';

/// Browsing cakes never needs an account. Use [AuthGate.ensureSignedIn]
/// right before something that does (profile, checkout, orders): it opens
/// the sign-in screen on top of the current page and returns to it after.
class AuthGate {
  AuthGate._();

  /// Route argument telling the sign-in screen to pop back with `true`
  /// instead of replacing the whole stack.
  static const String returnAfterSignIn = 'returnAfterSignIn';

  static Future<bool> ensureSignedIn(BuildContext context) async {
    if (await AuthRepository.isLoggedIn()) return true;
    if (!context.mounted) return false;
    final result = await Navigator.of(context).pushNamed(
      '/login',
      arguments: returnAfterSignIn,
    );
    return result == true;
  }

  /// Pushes [routeName] once the user is signed in (asks them to sign in
  /// first when needed).
  static Future<void> pushWhenSignedIn(
    BuildContext context,
    String routeName,
  ) async {
    if (!await ensureSignedIn(context)) return;
    if (!context.mounted) return;
    await Navigator.of(context).pushNamed(routeName);
  }

  /// Where to go after a successful sign-in or registration.
  static void finishSignIn(BuildContext context, {required bool isAdmin}) {
    final navigator = Navigator.of(context);
    if (isAdmin) {
      navigator.pushNamedAndRemoveUntil('/admin', (_) => false);
      return;
    }
    final returning =
        ModalRoute.of(context)?.settings.arguments == returnAfterSignIn;
    if (returning && navigator.canPop()) {
      navigator.pop(true);
      return;
    }
    navigator.pushNamedAndRemoveUntil('/home', (_) => false);
  }

  /// Leaves the sign-in screen without signing in: back to where the user
  /// was, or to the shop when sign-in was the first screen.
  static void continueAsGuest(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(false);
    } else {
      navigator.pushNamedAndRemoveUntil('/home', (_) => false);
    }
  }
}
