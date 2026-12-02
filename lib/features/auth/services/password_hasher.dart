import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class PasswordHasher {
  static const _iterations = 60000;
  static const _saltLength = 16;

  static String hash(String password) {
    final random = Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    final derived = _derive(password, salt, _iterations);
    return [
      'pbkdf2-sha256',
      '$_iterations',
      _toHex(salt),
      _toHex(derived),
    ].join('|');
  }

  static bool verify(String password, String storedHash) {
    final parts = storedHash.split('|');
    if (parts.length != 4 || parts[0] != 'pbkdf2-sha256') return false;

    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations < 10000 || iterations > 300000) {
      return false;
    }

    final salt = _fromHex(parts[2]);
    final expected = _fromHex(parts[3]);
    if (salt.length < 8 || expected.length != 32) return false;
    final actual = _derive(password, salt, iterations);
    var difference = 0;
    for (var index = 0; index < expected.length; index++) {
      difference |= expected[index] ^ actual[index];
    }
    return difference == 0;
  }

  static List<int> _derive(String password, List<int> salt, int iterations) {
    final hmac = Hmac(sha256, utf8.encode(password));
    var current = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final derived = List<int>.from(current);
    for (var round = 1; round < iterations; round++) {
      current = hmac.convert(current).bytes;
      for (var index = 0; index < derived.length; index++) {
        derived[index] ^= current[index];
      }
    }
    return derived;
  }

  static String _toHex(List<int> bytes) =>
      bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

  static List<int> _fromHex(String value) {
    if (value.length.isOdd || !RegExp(r'^[0-9a-f]+$').hasMatch(value)) {
      return const [];
    }
    return [
      for (var index = 0; index < value.length; index += 2)
        int.parse(value.substring(index, index + 2), radix: 16),
    ];
  }
}
