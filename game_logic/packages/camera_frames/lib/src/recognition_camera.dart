import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'frame_hub.dart';
import 'hold_orientation.dart';
import 'orientation_guard.dart';

/// La caméra partagée par les modules de reconnaissance.
///
/// Responsabilités :
/// - choisir la caméra (avant ou arrière) et créer un `CameraController`
///   correctement configuré pour la reconnaissance ;
/// - brancher ce contrôleur sur le [hub] ;
/// - libérer puis recréer la caméra quand l'application passe en arrière-plan
///   ([pause] / [resume]) ou quand on change de caméra ([open]) ;
/// - avec [lockedOrientation], suspendre la détection tant que le téléphone
///   n'est pas tenu dans cette orientation ([isHeldCorrectly]).
///
/// Les modules de reconnaissance ne connaissent que [hub] ; l'interface
/// n'utilise que [controller] (pour `CameraPreview`).
///
/// Les opérations sont exécutées l'une après l'autre dans l'ordre d'appel :
/// des appels rapprochés (cycle de vie, double tap) ne se chevauchent pas.
class RecognitionCamera {
  /// [gravitySource] remplace l'accéléromètre dans les tests.
  RecognitionCamera({
    this.resolution = ResolutionPreset.medium,
    this.lockedOrientation,
    @visibleForTesting Stream<GravityReading> Function()? gravitySource,
  }) : _guard = switch (lockedOrientation) {
         null => null,
         final orientation => OrientationGuard(
           expected: _holdOrientationOf(orientation),
           gravity: gravitySource,
         ),
       } {
    _guard?.isHeldCorrectly.addListener(_onHoldChanged);
  }

  /// Résolution demandée. `medium` suffit : les modèles travaillent en
  /// 224 à 320 px, et une image plus petite coûte moins cher à convertir.
  final ResolutionPreset resolution;

  /// Orientation imposée à la caméra, ou `null` pour suivre l'appareil.
  ///
  /// **À renseigner si l'interface de l'app est verrouillée** (par exemple
  /// `DeviceOrientation.portraitUp` avec `SystemChrome.setPreferredOrientations`).
  /// Sinon, sur iOS, la caméra suit la position physique du téléphone alors
  /// que l'interface reste en portrait : tenu à l'horizontale, l'aperçu est
  /// écrasé. Avec le verrouillage, l'aperçu et les images analysées restent
  /// dans l'orientation de l'interface, comme sur Android.
  ///
  /// La détection est alors suspendue tant que le téléphone n'est pas tenu
  /// dans cette orientation (voir [isHeldCorrectly]).
  final DeviceOrientation? lockedOrientation;

  /// Diffuse les images aux modules. Les inscriptions survivent aux
  /// changements de caméra.
  final FrameHub hub = FrameHub();

  final OrientationGuard? _guard;
  final ValueNotifier<CameraController?> _controller = ValueNotifier(null);
  CameraLensDirection? _requestedLens;
  Future<void> _pending = Future.value();
  bool _isDisposed = false;

  /// Le contrôleur actif, ou `null` si la caméra est fermée ou en pause.
  ///
  /// Il change à chaque [open], [pause] et [resume] : écoutez-le (par exemple
  /// avec un `ValueListenableBuilder`) pour reconstruire `CameraPreview`.
  ValueListenable<CameraController?> get controller => _controller;

  /// `false` quand le téléphone n'est pas tenu dans [lockedOrientation] : les
  /// images ne sont alors plus transmises aux modules. L'interface doit
  /// afficher un message (par exemple « Tenez le téléphone à la verticale »).
  /// Toujours `true` sans [lockedOrientation].
  ValueListenable<bool> get isHeldCorrectly => _guard?.isHeldCorrectly ?? _alwaysHeldCorrectly;
  static final _alwaysHeldCorrectly = ValueNotifier(true);

  /// La caméra demandée par le dernier [open], conservée pendant une pause.
  CameraLensDirection? get lensDirection => _requestedLens;

  /// Ouvre la caméra [lens] et démarre la diffusion des images.
  ///
  /// Si cette direction n'existe pas sur l'appareil, la première caméra
  /// disponible est utilisée. Remplace la caméra déjà ouverte, le cas échéant.
  ///
  /// Lève une [CameraException] si l'accès est refusé (code
  /// `CameraAccessDenied`) et une [StateError] si l'appareil n'a pas de caméra.
  Future<void> open(CameraLensDirection lens) => _serialized(() async {
    _requestedLens = lens;
    await _release();
    await _acquire(lens);
  });

  /// Libère la caméra en gardant la direction choisie.
  ///
  /// À appeler quand l'application devient `inactive` : iOS et Android
  /// exigent de rendre la caméra en arrière-plan.
  Future<void> pause() => _serialized(_release);

  /// Rouvre la caméra choisie avant [pause]. Sans effet si aucune caméra n'a
  /// été ouverte ou si elle l'est déjà.
  Future<void> resume() => _serialized(() async {
    final lens = _requestedLens;
    if (lens == null || _controller.value != null) return;
    await _acquire(lens);
  });

  /// Ferme la caméra et oublie la direction choisie.
  Future<void> close() => _serialized(() async {
    _requestedLens = null;
    await _release();
  });

  /// Ferme la caméra définitivement. L'instance n'est plus utilisable.
  Future<void> dispose() async {
    if (_isDisposed) return;
    final closing = close();
    _isDisposed = true; // refuse toute nouvelle opération dès maintenant
    await closing;
    _guard?.isHeldCorrectly.removeListener(_onHoldChanged);
    await _guard?.dispose();
    _controller.dispose();
  }

  Future<void> _acquire(CameraLensDirection lens) async {
    final camera = await _findCamera(lens);
    final controller = CameraController(
      camera,
      resolution,
      enableAudio: false,
      imageFormatGroup: FrameHub.recommendedImageFormatGroup,
    );
    try {
      await controller.initialize();
      if (lockedOrientation case final orientation?) {
        await controller.lockCaptureOrientation(orientation);
      }
      await hub.start(controller);
      _guard?.start();
    } catch (_) {
      await controller.dispose();
      rethrow;
    }
    _controller.value = controller;
  }

  Future<void> _release() async {
    final controller = _controller.value;
    if (controller == null) return;
    // Retirer le contrôleur de l'interface avant de le libérer : un
    // CameraPreview construit sur un contrôleur libéré lève une erreur.
    _controller.value = null;
    await _guard?.stop();
    await hub.stop();
    await controller.dispose();
  }

  void _onHoldChanged() => hub.isSuspended = !isHeldCorrectly.value;

  static HoldOrientation _holdOrientationOf(DeviceOrientation orientation) => switch (orientation) {
    DeviceOrientation.portraitUp || DeviceOrientation.portraitDown => HoldOrientation.portrait,
    DeviceOrientation.landscapeLeft ||
    DeviceOrientation.landscapeRight => HoldOrientation.landscape,
  };

  Future<CameraDescription> _findCamera(CameraLensDirection lens) async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) throw StateError('Aucune caméra disponible sur cet appareil.');
    return cameras.firstWhere(
      (camera) => camera.lensDirection == lens,
      orElse: () => cameras.first,
    );
  }

  /// Enchaîne [operation] après les opérations déjà demandées. Une opération
  /// qui échoue transmet son erreur à son appelant sans bloquer les suivantes.
  Future<void> _serialized(Future<void> Function() operation) {
    if (_isDisposed) throw StateError('RecognitionCamera a déjà été libérée.');
    final result = _pending.then((_) => operation());
    _pending = result.catchError((Object _) {});
    return result;
  }
}
