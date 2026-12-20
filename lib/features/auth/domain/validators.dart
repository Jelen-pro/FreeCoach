String? validateEmail(String? v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim())
    ? null
    : 'Enter a valid email';

String? validatePassword(String? v) =>
    (v ?? '').length >= 8 ? null : 'Use at least 8 characters';

String? validateCode(String? v) =>
    RegExp(r'^\d{6,10}$').hasMatch((v ?? '').trim())
    ? null
    : 'Enter the code from the email';
