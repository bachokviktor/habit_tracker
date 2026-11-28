final _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Please enter your name';
  if (value.trim().length < 2) return 'Name is too short';
  return null;
}

String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Please enter your email';
  if (!_emailPattern.hasMatch(value.trim())) {
    return 'Enter a valid email address';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Please enter a password';
  if (value.length < 6) return 'Password must be at least 6 characters';
  if (!value.contains(RegExp(r'\d'))) return 'Password must contain a digit';
  return null;
}

String? validateRequired(String? value, String field) =>
    value == null || value.trim().isEmpty ? 'Please enter $field' : null;
