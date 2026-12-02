import '../constants/ui_constants.dart';
import '../constants/validation_constants.dart';

mixin FormValidationMixin {
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return UiConstants.signUpValidationNameEmpty;
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return UiConstants.signUpValidationEmailEmpty;
    }
    if (!RegExp(ValidationConstants.emailPattern).hasMatch(value.trim())) {
      return UiConstants.signUpValidationEmailInvalid;
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return UiConstants.signUpValidationPasswordEmpty;
    }
    if (value.length < 6) {
      return UiConstants.signUpValidationPasswordTooShort;
    }
    return null;
  }

  String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return UiConstants.signUpValidationConfirmPasswordEmpty;
    }
    if (value != password) {
      return UiConstants.signUpValidationPasswordMismatch;
    }
    return null;
  }
}
