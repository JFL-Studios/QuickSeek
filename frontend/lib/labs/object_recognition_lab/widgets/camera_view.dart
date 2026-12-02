import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

/// L'aperçu de la caméra partagée, reconstruit à chaque changement de
/// contrôleur (changement de caméra, retour au premier plan).
///
/// Avec [showAnalysisRegion], un cadre montre la zone réellement analysée par
/// le classifieur ImageNet : l'objet doit le remplir.
class CameraView extends StatelessWidget {
  const CameraView({required this.camera, required this.showAnalysisRegion, super.key});

  final RecognitionCamera camera;
  final bool showAnalysisRegion;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: ValueListenableBuilder(
      valueListenable: camera.controller,
      builder: (context, controller, _) {
        if (controller == null || !controller.value.isInitialized) {
          return const Center(child: CircularProgressIndicator());
        }
        // aspectRatio est donné en paysage (largeur / hauteur du capteur) ;
        // l'écran est en portrait.
        return Center(
          child: AspectRatio(
            aspectRatio: 1 / controller.value.aspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(controller),
                if (showAnalysisRegion) const _AnalysisRegionFrame(),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Le carré central analysé par le classifieur. L'aperçu montre l'image
/// entière sans la rogner : un carré de l'image est donc un carré à l'écran.
class _AnalysisRegionFrame extends StatelessWidget {
  const _AnalysisRegionFrame();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = imageNetAnalysisRegionFraction * constraints.biggest.shortestSide;
      return Center(
        child: Container(
          width: side,
          height: side,
          alignment: Alignment.topCenter,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: Text(
              "Remplissez le cadre avec l'objet",
              style: TextStyle(color: Colors.white, shadows: [Shadow(blurRadius: 4)]),
            ),
          ),
        ),
      );
    },
  );
}
