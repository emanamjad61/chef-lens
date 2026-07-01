class Validators {
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? requiredText(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final required = requiredText(value, fieldName: 'Email');
    if (required != null) {
      return required;
    }
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Enter a valid email.';
    }
    return null;
  }

  static String? password(String? value) {
    final required = requiredText(value, fieldName: 'Password');
    if (required != null) {
      return required;
    }
    if (value!.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }
}
