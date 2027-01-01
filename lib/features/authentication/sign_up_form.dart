import 'package:daily_tracker_feature/features/authentication/models/create_user_request.dart';
import 'package:daily_tracker_feature/features/authentication/presentation/cubit/sign_up_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:app_core/core/routing/navigation_keys.dart';
import 'package:ui_kit/widgets/non_responsive_widgets/widgets.dart';

import '../../core/daily_tracker_router_module.dart';
import '../../shared/constants/ui_constants.dart';
import '../../shared/mixins/form_validation_mixin.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> with FormValidationMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    final request = CreateUserRequest(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
    final loaderContext = NavigationKeys.navigatorKey.currentContext;
    loaderContext?.loaderOverlay.show();
    try {
      await context.read<SignUpCubit>().signUp(
            name: request.name,
            email: request.email,
            password: request.password,
          );
    } finally {
      loaderContext?.loaderOverlay.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignUpCubit, SignUpState>(
      listener: (context, state) {
        if (state is SignUpSuccess) {
          GoRouter.of(context).go(DailyTrackerRouterModule.logInPath);
        }
      },
      child: _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      // Don't remove this code, will uncomment this in future
      // decoration: const BoxDecoration(
      //   image: DecorationImage(
      //     image: AssetImage(
      //       'assets/auth/landscape_backgroun.png',
      //       package: 'daily_tracker_feature',
      //     ),
      //     opacity: 0.4,
      //   ),
      // ),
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
                    child: const Text(
                      UiConstants.signUpTitle,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                // Name field
                CustomTextField(
                  controller: _nameController,
                  label: UiConstants.signUpNameLabel,
                  validator: validateName,
                ),
                const SizedBox(height: 16),

                // Email field
                CustomTextField(
                  controller: _emailController,
                  label: UiConstants.signUpEmailLabel,
                  validator: validateEmail,
                ),
                const SizedBox(height: 16),

                // Password field
                CustomTextField(
                  controller: _passwordController,
                  label: UiConstants.signUpPasswordLabel,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: validatePassword,
                ),
                const SizedBox(height: 16),

                // Confirm password field
                CustomTextField(
                  controller: _confirmPasswordController,
                  label: UiConstants.signUpConfirmPasswordLabel,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () => setState(() =>
                        _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                  validator: (value) =>
                      validateConfirmPassword(value, _passwordController.text),
                ),
                const SizedBox(height: 24),

                // Sign Up button
                BlocBuilder<SignUpCubit, SignUpState>(
                  builder: (context, state) {
                    return ElevatedButton(
                      onPressed: state is SignUpLoading ? null : _signUp,
                      child: state is SignUpLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(UiConstants.signUpButtonLabel),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // Back to login
                TextButton(
                  onPressed: () => GoRouter.of(context)
                      .go(DailyTrackerRouterModule.logInPath),
                  child: const Text(UiConstants.signUpAlreadyHaveAccountLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
