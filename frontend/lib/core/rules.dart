import '../l10n/strings.dart';

/// Rules hard-coded from `backend/docs/api.md` (there is no /v1/meta).
abstract final class Rules {
  static const nicknameMax = 24;
  static const codeLength = 6;
  static const codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const minCompletionDelay = Duration(seconds: 1);

  static String normalizeCode(String raw) =>
      raw.toUpperCase().split('').where(codeAlphabet.contains).take(codeLength).join();

  static bool isValidCode(String code) =>
      code.length == codeLength && code.split('').every(codeAlphabet.contains);

  /// Returns a message in the app language, or null if the nickname is valid.
  static String? nicknameError(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return S.current.nicknameRequired;
    if (value.runes.length > nicknameMax) return S.current.nicknameTooLong(nicknameMax);
    final hasControl = value.runes.any((r) => r < 0x20 || (r >= 0x7f && r <= 0x9f));
    if (hasControl) return S.current.nicknameBadChar;
    return null;
  }
}
