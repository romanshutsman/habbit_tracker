class ValidationMessages {
  static const String requiredNameField = 'Please enter a title';
  static const String requiredDescriptionField = 'Please enter a description';
  static const String reminderTimeField = 'Please select a Reminder Time';
}

enum ValidationType {
  requiredNameField,
  requiredDescriptionField,
  reminderTimeField,
}

const Map<ValidationType, String> validationMessages = {
  ValidationType.requiredNameField: ValidationMessages.requiredNameField,
  ValidationType.requiredDescriptionField:
      ValidationMessages.requiredDescriptionField,
  ValidationType.reminderTimeField: ValidationMessages.reminderTimeField,
};

class ValidatingConstants {
  static const int maxTitleLength = 20;
  static const int maxDescriptionLength = 100;
}
