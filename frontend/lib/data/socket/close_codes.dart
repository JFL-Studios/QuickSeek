abstract final class WsCloseCodes {
  static const normal = 1000;
  static const goingAway = 1001;
  static const serviceRestart = 1012;
  static const unauthorized = 4001;
  static const sessionNotFound = 4004;
  static const replaced = 4008;
  static const slowConsumer = 4009;
  static const kicked = 4010;
  static const sessionClosed = 4011;
}

sealed class CloseDecision {
  const CloseDecision();
}

final class ReconnectBackoff extends CloseDecision {
  const ReconnectBackoff();
}

final class ReconnectImmediately extends CloseDecision {
  const ReconnectImmediately();
}

final class IgnoreClose extends CloseDecision {
  const IgnoreClose();
}

final class StopSession extends CloseDecision {
  const StopSession(this.message);
  final String message;
}

CloseDecision decideClose(int? code) => switch (code) {
  WsCloseCodes.normal || WsCloseCodes.replaced => const IgnoreClose(),
  WsCloseCodes.slowConsumer => const ReconnectImmediately(),
  WsCloseCodes.kicked => const StopSession("Tu as été retiré de l'expédition"),
  WsCloseCodes.unauthorized ||
  WsCloseCodes.sessionNotFound ||
  WsCloseCodes.sessionClosed => const StopSession("Cette expédition n'existe plus"),
  _ => const ReconnectBackoff(),
};
