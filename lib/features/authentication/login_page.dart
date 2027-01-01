import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:daily_tracker_feature/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:app_core/core/routing/navigation_keys.dart';

import 'package:ui_kit/widgets/non_responsive_widgets/widgets.dart';
import '../../core/daily_tracker_router_module.dart';
import '../../shared/constants/ui_constants.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  bool _showServerNotice = true;
  final TextEditingController _emailController =
      TextEditingController(text: UiConstants.devEmail);
  final TextEditingController _passwordController =
      TextEditingController(text: UiConstants.devPassword);

  @override
  void initState() {
    super.initState();
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;
    final loaderContext = NavigationKeys.navigatorKey.currentContext;
    loaderContext?.loaderOverlay.show();
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      final status = await context
          .read<AuthCubit>()
          .validateUserCredentials(email, password);
      if (status && mounted) {
        GoRouter.of(context).go(DailyTrackerRouterModule.profilesPath);
      }
    } finally {
      loaderContext?.loaderOverlay.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      // Don't remove this code, will uncomment this in future
      // decoration: const BoxDecoration(
      //     image: DecorationImage(
      //         image: AssetImage(
      //           'assets/auth/landscape_backgroun.png',
      //           package: 'daily_tracker_feature',
      //         ),
      //         opacity: 0.4)
      //         ),
      child: Card(
        elevation: 20,
        child: Container(
          padding: const EdgeInsets.all(24.0),
          width: (MediaQuery.sizeOf(context).width - 32).clamp(0.0, 480.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Title(
                      color: Colors.black,
                      child: const Text(UiConstants.loginTitle,
                          style: TextStyle(
                              fontSize: 30, fontWeight: FontWeight.bold))),
                ),
                if (_showServerNotice) ...[
                  MaterialBanner(
                    content: const Text(
                      'The free server may take 3–5 minutes to respond to the first login or sign-up request. After that, you can use the app normally.',
                    ),
                    leading: const Icon(Icons.info_outline),
                    forceActionsBelow: true,
                    actions: [
                      TextButton(
                        onPressed: () =>
                            setState(() => _showServerNotice = false),
                        child: const Text('Dismiss'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
                CustomTextField(
                  controller: _emailController,
                  label: UiConstants.loginEmailLabel,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passwordController,
                  label: UiConstants.loginPasswordLabel,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _login,
                  child: const Text(UiConstants.loginButtonLabel),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => GoRouter.of(context)
                      .go(DailyTrackerRouterModule.signUpPath),
                  child: const Text(UiConstants.loginSignUpButtonLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
