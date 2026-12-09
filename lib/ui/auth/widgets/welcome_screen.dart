import 'package:cadavre_exquisite/ui/core/themes/app_colors.dart';
import 'package:cadavre_exquisite/ui/core/ui/background.dart';
import 'package:cadavre_exquisite/ui/core/ui/button.dart';
import 'package:cadavre_exquisite/l10n/app_localizations.dart';
import 'package:cadavre_exquisite/ui/home/widgets/home_screen.dart';
import 'package:cadavre_exquisite/ui/auth/widgets/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cadavre_exquisite/data/repositories/auth/auth_repository.dart';
import 'package:cadavre_exquisite/data/repositories/feature_flags/feature_flags_repository.dart';
import 'package:cadavre_exquisite/ui/auth/view_models/welcome_view_model.dart';
import 'package:cadavre_exquisite/domain/models/app_config.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cadavre_exquisite/utils/command.dart';

import '../../core/ui/cream_card.dart';

/// First screen for signed-out users: Google sign-in, Sign in with Apple on
/// iOS (and email login in debug builds, or on iOS when the Firestore flag
/// is on), and the terms of use that signing in accepts. Creates its [WelcomeViewModel] once, in `initState` (see
/// `ChatScreen`).
class WelcomeScreen extends StatefulWidget {
  static String id = "welcome_screen";

  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation animation;
  late final WelcomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WelcomeViewModel(
      authRepository: context.read<AuthRepository>(),
      featureFlags: context.read<FeatureFlagsRepository>(),
    );
    _viewModel.signInWithGoogle.addListener(_onGoogleSignInChanged);
    _viewModel.signInWithApple.addListener(_onAppleSignInChanged);
    controller = AnimationController(
      duration: Duration(seconds: 1),
      vsync: this,
    );

    animation = CurvedAnimation(parent: controller, curve: Curves.decelerate);
    controller.forward();
    controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _viewModel.signInWithGoogle.removeListener(_onGoogleSignInChanged);
    _viewModel.signInWithApple.removeListener(_onAppleSignInChanged);
    _viewModel.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Background(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          // y = 0.5 centers the buttons at three quarters of the height.
          child: Align(
            alignment: const Alignment(0.0, 0.5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Row(
                //   children: <Widget>[
                //     Hero(
                //       tag: "logo",
                //       child: SizedBox(
                //         height: animation.value * 100,
                //         child: Image.asset('images/logo.png'),
                //       ),
                //     ),
                //     Expanded(
                //       child: Text(
                //         'Cadavre Exquisite',
                //         style: TextStyle(
                //           color: AppColors.ink,
                //           fontSize: 36.0,
                //           fontWeight: FontWeight.w900,
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
                // ChatButton(
                //   text: AppLocalizations.of(context)!.registerButton,
                //   color: AppColors.primaryDark,
                //   onPressed: () {
                //     Navigator.pushNamed(context, RegistrationScreen.id);
                //   },
                // ),
                ListenableBuilder(
                  listenable: Listenable.merge([
                    _viewModel.signInWithGoogle,
                    _viewModel.signInWithApple,
                  ]),
                  builder: (context, _) {
                    final l10n = AppLocalizations.of(context)!;
                    if (_viewModel.signingIn) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // Apple's style: a black button with the Apple logo,
                        // as prominent as Google's.
                        if (_viewModel.showAppleSignIn)
                          ChatButton(
                            text: l10n.appleSignInButton,
                            color: Colors.black,
                            icon: const Icon(
                              Icons.apple,
                              size: 22.0,
                              color: Colors.white,
                            ),
                            onPressed: _viewModel.signInWithApple.execute,
                          ),
                        ChatButton(
                          text: l10n.googleSignInButton,
                          color: Colors.white,
                          icon: SvgPicture.asset(
                            'images/google_g.svg',
                            height: 20.0,
                            width: 20.0,
                          ),
                          onPressed: _viewModel.signInWithGoogle.execute,
                        ),
                      ],
                    );
                  },
                ),
                // Email/password login, below the sign-in buttons: debug
                // builds, and iOS while the `appConfig/flags.iosEmailLogin`
                // flag is on.
                ListenableBuilder(
                  listenable: _viewModel,
                  builder: (context, _) => _viewModel.showEmailLogin
                      ? ChatButton(
                          text: AppLocalizations.of(context)!.loginButton,
                          color: AppColors.primary,
                          onPressed: () {
                            Navigator.pushNamed(context, LoginScreen.id);
                          },
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 16.0),
                CreamCard(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          AppLocalizations.of(context)!.termsNotice,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 13.0, color: AppColors.ink),
                        ),
                        Center(
                          child: TextButton(
                            onPressed: _showTerms,
                            child:
                                Text(AppLocalizations.of(context)!.termsButton),
                          ),
                        )
                      ]),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTerms() {
    showDialog<void>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.termsTitle),
          content: SingleChildScrollView(
            child: SelectableText(l10n.termsBody(kSupportEmail)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.closeButton),
            ),
          ],
        );
      },
    );
  }

  void _onGoogleSignInChanged() =>
      _onSignInChanged(_viewModel.signInWithGoogle);

  void _onAppleSignInChanged() => _onSignInChanged(_viewModel.signInWithApple);

  void _onSignInChanged(Command0<bool> signIn) {
    if (signIn.running) return;
    if (signIn.error != null) {
      signIn.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.loginFailed),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    // False: the user dismissed the account picker or the Apple sheet; stay
    // here.
    if (signIn.completed && signIn.value == true) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        HomeScreen.id,
        (route) => false,
      );
    }
  }
}
