/// Form validation helpers used across document and journal editors.
abstract final class Validators {
  static String? requiredText(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    if (value.trim().length < 2) {
      return '$label must be at least 2 characters';
    }
    return null;
  }

  static String? optionalReference(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (value.trim().length < 3) {
      return 'Reference number looks too short';
    }
    return null;
  }

  static String? noteBody(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Write a short summary or takeaway';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required';
    }
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Password is required';
    }
    if (raw.length < 8) {
      return 'Use at least 8 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(raw)) {
      return 'Include at least one uppercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(raw)) {
      return 'Include at least one number';
    }
    return null;
  }

  static String? confirmPassword(String? value, String expected) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != expected) {
      return 'Passwords do not match';
    }
    return null;
  }
}
