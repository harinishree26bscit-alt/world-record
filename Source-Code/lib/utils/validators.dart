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
}
