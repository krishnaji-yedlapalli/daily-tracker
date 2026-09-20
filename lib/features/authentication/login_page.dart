import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:daily_tracker_feature/features/authentication/presentation/cubit/auth_cubit.dart';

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
  final TextEditingController _emailController =
      TextEditingController(text: UiConstants.devEmail);
  final TextEditingController _passwordController =
      TextEditingController(text: UiConstants.devPassword);

  @override
  void initState() {
    super.initState();
  }

  void _login() async {
    if (_formKey.currentState!.validate()) {
      // Perform login logic
      final String email = _emailController.text.trim();
      final String password = _passwordController.text.trim();

      final status = await context
          .read<AuthCubit>()
          .validateUserCredentials(email, password);
      if (status && mounted) {
        GoRouter.of(context).go(DailyTrackerRouterModule.profilesPath);
      }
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
          width: MediaQuery.of(context).size.width / 2.5,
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
