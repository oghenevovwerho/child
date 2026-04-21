// ---------------------------------------------------------------------------
// Generate random email for testing
// ---------------------------------------------------------------------------
import 'dart:math';

String generateRandomEmail() {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final random = Random();
  final username = List.generate(
    8,
    (index) => chars[random.nextInt(chars.length)],
  ).join();
  return '$username@test.com';
}
