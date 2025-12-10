import 'dart:math';

class UidGenerator {
  static String generate(String role) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(9999).toString().padLeft(4, '0');
    return '${role.toLowerCase()}_${timestamp}_$random';
  }
}
