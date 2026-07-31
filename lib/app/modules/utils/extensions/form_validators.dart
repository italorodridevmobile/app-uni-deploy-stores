class FormValidators {
  static bool isRequired(String? value) => value != null && value.trim().isNotEmpty;

  static bool isValidEmail(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    return RegExp(r'^[\w\.\-\+]+@[\w\-]+\.[\w\.\-]+$').hasMatch(value.trim());
  }

  static bool isValidPhone(String? value) {
    if (value == null) return false;
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 10 && digits.length <= 11;
  }

  /// URLs são sempre opcionais nos formulários do módulo: vazio é válido,
  /// mas se preenchido precisa ser um endereço http(s) minimamente válido.
  static bool isValidUrlOrEmpty(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    final uri = Uri.tryParse(value.trim());
    return uri != null && (uri.isScheme('HTTP') || uri.isScheme('HTTPS'));
  }

  static bool isValidDateRange({
    required DateTime? start,
    required DateTime? end,
  }) {
    if (start == null || end == null) return true;
    return end.isAfter(start) || end.isAtSameMomentAs(start);
  }

  static bool maxLength(String? value, int max) {
    if (value == null) return true;
    return value.length <= max;
  }
}
