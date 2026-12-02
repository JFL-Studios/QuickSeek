import '../models/pose_frame.dart';
import 'pose_geometry.dart';

/// Type de cadrage attendu devant la caméra pour un mouvement donné.
enum PoseFraming {
  /// Buste et bras (ex. geste 6-7) : tête, épaules et poignets visibles.
  upperBody,

  /// Corps complet debout (ex. jumping jacks, sauts) : tête, épaules, hanches
  /// et genoux visibles dans l'ordre anatomique.
  fullBody,

  /// Posture libre (ex. push-ups de profil ou de 3/4) : épaules, au moins un
  /// bras complet et au moins une hanche visibles.
  any,
}

/// État de qualité et de stabilisation de la détection du joueur.
final class PoseQualityStatus {
  const PoseQualityStatus({
    required this.isFrameValid,
    required this.isReady,
    required this.stability,
    required this.hint,
  });

  /// `true` si la pose courante a des points visibles et des proportions
  /// anatomiques réalistes dans le cadre.
  final bool isFrameValid;

  /// `true` une fois la pose valide et stable sur plusieurs images d'affilée :
  /// le joueur est bien détecté et prêt.
  final bool isReady;

  /// Avancement vers la validation stable (`0` à `1`).
  final double stability;

  /// Message court en français à afficher au joueur (ex. « Tu es bien détecté ! »
  /// ou « Reculez pour montrer tout le corps »).
  final String hint;

  @override
  bool operator ==(Object other) =>
      other is PoseQualityStatus &&
      other.isFrameValid == isFrameValid &&
      other.isReady == isReady &&
      other.stability == stability &&
      other.hint == hint;

  @override
  int get hashCode => Object.hash(isFrameValid, isReady, stability, hint);

  @override
  String toString() =>
      'PoseQualityStatus(valid=$isFrameValid, ready=$isReady, '
      'stability=${stability.toStringAsFixed(2)}, "$hint")';
}

/// Vérifie qu'une [PoseFrame] correspond à une personne réellement cadrée avec
/// des proportions anatomiques réalistes, et confirme la stabilité sur
/// [requiredStableFrames] images consécutives.
class PoseReadinessTracker {
  PoseReadinessTracker({
    this.framing = PoseFraming.upperBody,
    this.requiredStableFrames = 4,
    this.minVisibility = 0.55,
    this.maxFrameJump = 0.14,
  }) {
    if (requiredStableFrames < 1) {
      throw ArgumentError.value(requiredStableFrames, 'requiredStableFrames', 'Au moins 1.');
    }
  }

  final PoseFraming framing;
  final int requiredStableFrames;
  final double minVisibility;

  /// Déplacement maximal du centre des épaules entre deux images consécutives
  /// pour considérer le squelette stable (rejette les téléportations de bruit).
  final double maxFrameJump;

  int _stableCount = 0;
  bool _hasBeenReady = false;
  PosePoint? _previousAnchor;

  /// `true` dès que la personne a été détectée de façon stable.
  bool get isReady => _hasBeenReady;

  void reset() {
    _stableCount = 0;
    _hasBeenReady = false;
    _previousAnchor = null;
  }

  /// Évalue la pose courante et retourne le [PoseQualityStatus] à afficher.
  PoseQualityStatus update(PoseFrame pose) {
    final issue = _validatePose(pose);
    if (issue != null) {
      _stableCount = 0;
      _previousAnchor = null;
      return PoseQualityStatus(
        isFrameValid: false,
        isReady: _hasBeenReady,
        stability: 0,
        hint: issue,
      );
    }

    final anchor = _shoulderAnchor(pose)!;
    final previous = _previousAnchor;
    _previousAnchor = anchor;

    if (previous != null && PoseGeometry.distance(previous, anchor) > maxFrameJump) {
      // Le squelette vient de sauter brutalement : on repart à 1.
      _stableCount = 1;
      return PoseQualityStatus(
        isFrameValid: true,
        isReady: _hasBeenReady,
        stability: (_stableCount / requiredStableFrames).clamp(0.0, 1.0),
        hint: 'Stabilisation du squelette…',
      );
    }

    if (_stableCount < requiredStableFrames) {
      _stableCount++;
    }
    if (_stableCount >= requiredStableFrames) {
      _hasBeenReady = true;
    }

    final stability = (_stableCount / requiredStableFrames).clamp(0.0, 1.0);
    return PoseQualityStatus(
      isFrameValid: true,
      isReady: _hasBeenReady,
      stability: stability,
      hint: _hasBeenReady ? 'Tu es bien détecté !' : 'Ne bouge pas, détection…',
    );
  }

  /// Retourne `null` si la pose est anatomiquement crédible et bien cadrée,
  /// sinon une consigne courte expliquant quoi corriger.
  String? _validatePose(PoseFrame pose) {
    if (!pose.hasPose) return 'Placez-vous devant la caméra';

    final ls = pose.point(PoseLandmarkIndex.leftShoulder)!;
    final rs = pose.point(PoseLandmarkIndex.rightShoulder)!;
    if (!_isUsable(ls) && !_isUsable(rs)) {
      return 'Placez-vous devant la caméra';
    }

    return switch (framing) {
      PoseFraming.upperBody => _validateUpperBody(pose, ls, rs),
      PoseFraming.fullBody => _validateFullBody(pose, ls, rs),
      PoseFraming.any => _validateAnyPosture(pose, ls, rs),
    };
  }

  String? _validateUpperBody(PoseFrame pose, PosePoint ls, PosePoint rs) {
    final nose = pose.point(PoseLandmarkIndex.nose)!;
    final lw = pose.point(PoseLandmarkIndex.leftWrist)!;
    final rw = pose.point(PoseLandmarkIndex.rightWrist)!;

    if (!_isUsable(ls) || !_isUsable(rs) || !_isUsable(nose)) {
      return 'Placez le haut du corps dans le cadre';
    }
    if (!_isUsable(lw) || !_isUsable(rw)) {
      return 'Montrez vos deux mains devant vous';
    }

    final shoulderWidth = PoseGeometry.distance(ls, rs);
    if (shoulderWidth < 0.06) return 'Rapprochez-vous de la caméra';
    if (shoulderWidth > 0.85) return 'Reculez un peu de la caméra';

    final midShoulder = PoseGeometry.midpoint(ls, rs);
    if (nose.v >= midShoulder.v) {
      return 'Tenez-vous droit face à la caméra';
    }
    return null;
  }

  String? _validateFullBody(PoseFrame pose, PosePoint ls, PosePoint rs) {
    final nose = pose.point(PoseLandmarkIndex.nose)!;
    final lh = pose.point(PoseLandmarkIndex.leftHip)!;
    final rh = pose.point(PoseLandmarkIndex.rightHip)!;
    final lk = pose.point(PoseLandmarkIndex.leftKnee)!;
    final rk = pose.point(PoseLandmarkIndex.rightKnee)!;

    if (!_isUsable(ls) || !_isUsable(rs) || !_isUsable(nose)) {
      return 'Placez-vous face à la caméra';
    }
    if (!_isUsable(lh) || !_isUsable(rh) || !_isUsable(lk) || !_isUsable(rk)) {
      return 'Reculez pour montrer tout le corps';
    }

    final shoulderWidth = PoseGeometry.distance(ls, rs);
    if (shoulderWidth < 0.06) return 'Rapprochez-vous de la caméra';
    if (shoulderWidth > 0.80) return 'Reculez pour montrer tout le corps';

    final midShoulder = PoseGeometry.midpoint(ls, rs);
    final midHip = PoseGeometry.midpoint(lh, rh);
    final midKnee = PoseGeometry.midpoint(lk, rk);

    // Ordre anatomique debout : tête < épaules < hanches < genoux (v croissant vers le bas).
    if (!(nose.v < midShoulder.v && midShoulder.v < midHip.v && midHip.v < midKnee.v)) {
      return 'Tenez-vous debout dans le cadre';
    }

    final torsoHeight = midHip.v - midShoulder.v;
    if (torsoHeight < 0.07 || torsoHeight > 0.65) {
      return 'Ajustez votre distance à la caméra';
    }

    final ratio = torsoHeight / shoulderWidth;
    if (ratio < 0.40 || ratio > 3.5) {
      return 'Stabilisation du squelette…';
    }
    return null;
  }

  String? _validateAnyPosture(PoseFrame pose, PosePoint ls, PosePoint rs) {
    final leftArmOk =
        _isUsable(ls) &&
        _isUsable(pose.point(PoseLandmarkIndex.leftElbow)!) &&
        _isUsable(pose.point(PoseLandmarkIndex.leftWrist)!);
    final rightArmOk =
        _isUsable(rs) &&
        _isUsable(pose.point(PoseLandmarkIndex.rightElbow)!) &&
        _isUsable(pose.point(PoseLandmarkIndex.rightWrist)!);
    if (!leftArmOk && !rightArmOk) {
      return 'Montrez clairement vos bras dans le cadre';
    }

    final lh = pose.point(PoseLandmarkIndex.leftHip)!;
    final rh = pose.point(PoseLandmarkIndex.rightHip)!;
    if (!_isUsable(lh) && !_isUsable(rh)) {
      return 'Reculez pour cadrer le torse et les bras';
    }

    final shoulder = _isUsable(ls) && _isUsable(rs)
        ? PoseGeometry.midpoint(ls, rs)
        : (_isUsable(ls) ? ls : rs);
    final hip = _isUsable(lh) && _isUsable(rh)
        ? PoseGeometry.midpoint(lh, rh)
        : (_isUsable(lh) ? lh : rh);
    final torsoLen = PoseGeometry.distance(shoulder, hip);
    if (torsoLen < 0.07 || torsoLen > 0.80) {
      return 'Ajustez votre distance à la caméra';
    }
    return null;
  }

  PosePoint? _shoulderAnchor(PoseFrame pose) {
    final ls = pose.point(PoseLandmarkIndex.leftShoulder);
    final rs = pose.point(PoseLandmarkIndex.rightShoulder);
    if (ls == null || rs == null) return null;
    if (_isUsable(ls) && _isUsable(rs)) return PoseGeometry.midpoint(ls, rs);
    if (_isUsable(ls)) return ls;
    if (_isUsable(rs)) return rs;
    return null;
  }

  bool _isUsable(PosePoint point) =>
      point.isVisible(minVisibility: minVisibility) &&
      point.u >= -0.05 &&
      point.u <= 1.05 &&
      point.v >= -0.05 &&
      point.v <= 1.05;
}
