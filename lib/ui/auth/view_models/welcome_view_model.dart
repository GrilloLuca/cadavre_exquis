import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:cadavre_exquisite/data/repositories/auth/auth_repository.dart';
import 'package:cadavre_exquisite/data/repositories/feature_flags/feature_flags_repository.dart';
import 'package:cadavre_exquisite/utils/command.dart';

/// Signing in with Google, or with Apple on iOS, from the welcome screen,
/// and whether the email/password login is offered too.
class WelcomeViewModel extends ChangeNotifier {
  WelcomeViewModel({
    required AuthRepository authRepository,
    required FeatureFlagsRepository featureFlags,
    bool? isIos,
    bool debugBuild = kDebugMode,
  })  : _auth = authRepository,
        _debugBuild = debugBuild {
    signInWithGoogle = Command0<bool>(_auth.signInWithGoogle);
    signInWithApple = Command0<bool>(_auth.signInWithApple);
    final ios =
        isIos ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);
    showAppleSignIn = ios;
    if (ios) {
      _flagSubscription = featureFlags.watchEmailLoginOnIos().listen((on) {
        if (on == _emailLoginOnIos) return;
        _emailLoginOnIos = on;
        notifyListeners();
      });
    }
  }

  final AuthRepository _auth;
  final bool _debugBuild;
  StreamSubscription<bool>? _flagSubscription;
  bool _emailLoginOnIos = false;

  /// Signs in with Google; its value is false if the user dismissed the
  /// account picker.
  late final Command0<bool> signInWithGoogle;

  /// Signs in with Apple; its value is false if the user dismissed the
  /// Apple sheet.
  late final Command0<bool> signInWithApple;

  /// Whether to offer Sign in with Apple: on iOS, where the App Store
  /// requires it next to Google (guideline 4.8).
  late final bool showAppleSignIn;

  /// Whether either sign-in is in progress, so the buttons give way to a
  /// spinner.
  bool get signingIn => signInWithGoogle.running || signInWithApple.running;

  /// Whether to show the email/password login button: always in debug
  /// builds, and on iOS while the `appConfig/flags.iosEmailLogin` flag is
  /// on (the App Store review signs in with a demo account).
  bool get showEmailLogin => _debugBuild || _emailLoginOnIos;

  @override
  void dispose() {
    _flagSubscription?.cancel();
    signInWithGoogle.dispose();
    signInWithApple.dispose();
    super.dispose();
  }
}
