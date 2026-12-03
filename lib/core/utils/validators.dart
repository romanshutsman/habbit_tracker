import '../constants/validation_constants.dart';

class Validators {
  static String? validateTextField(
    ValidationType validationType,
    String? value,
  ) {
    if (value == null || value.trim().isEmpty) {
      return validationMessages[validationType];
    }
    return null;
  }

  static String? validateTimeField(
    ValidationType validationType,
    Object? value,
  ) {
    if (value == null) {
      return validationMessages[validationType];
    }
    return null;
  }
}
