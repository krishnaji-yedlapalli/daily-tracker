
abstract class UiConstants {
  UiConstants._();

  // ---------------------------------------------------------------------------
  // Login screen
  // ---------------------------------------------------------------------------
  static const String loginTitle = 'Login';
  static const String loginEmailLabel = 'Email';
  static const String loginPasswordLabel = 'Password';
  static const String loginButtonLabel = 'Login';
  static const String loginSignUpButtonLabel = 'Sign Up';

  // ---------------------------------------------------------------------------
  // Sign Up screen
  // ---------------------------------------------------------------------------
  static const String signUpTitle = 'Sign Up';
  static const String signUpNameLabel = 'Name';
  static const String signUpEmailLabel = 'Email';
  static const String signUpPasswordLabel = 'Password';
  static const String signUpConfirmPasswordLabel = 'Confirm Password';
  static const String signUpButtonLabel = 'Sign Up';
  static const String signUpAlreadyHaveAccountLabel =
      'Already have an account? Login';

  // Validation messages
  static const String signUpValidationNameEmpty = 'Please enter your name';
  static const String signUpValidationEmailEmpty = 'Please enter your email';
  static const String signUpValidationEmailInvalid = 'Enter a valid email';
  static const String signUpValidationPasswordEmpty =
      'Please enter a password';
  static const String signUpValidationPasswordTooShort =
      'Password must be at least 6 characters';
  static const String signUpValidationConfirmPasswordEmpty =
      'Please confirm your password';
  static const String signUpValidationPasswordMismatch =
      'Passwords do not match';

  // ---------------------------------------------------------------------------
  // Dev credentials — only pre-filled in debug/dev builds.
  // TODO: move to dart-define or a gitignored dev_config.dart before sharing.
  // ---------------------------------------------------------------------------
  static const String devEmail = 'krishnajiyedlapalli60@gmail.com';
  static const String devPassword = '123456';
}
