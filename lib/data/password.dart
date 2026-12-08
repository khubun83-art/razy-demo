/// Rules for a new password, shared by registration and password change.
String? validateNewPassword(String? value) {
  if (value == null || value.length < 8) {
    return 'รหัสผ่านต้องมีอย่างน้อย 8 ตัวอักษร';
  }
  if (!RegExp(r'[A-Z]').hasMatch(value)) {
    return 'รหัสผ่านต้องมีตัวพิมพ์ใหญ่อย่างน้อย 1 ตัว (A-Z)';
  }
  return null;
}
