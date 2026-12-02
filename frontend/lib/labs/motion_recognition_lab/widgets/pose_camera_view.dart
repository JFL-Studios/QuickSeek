import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

/// Aperçu caméra avec le squelette [PoseOverlay] passé directement en `child`
/// de `CameraPreview` pour garantir exactement le même rectangle que la vidéo.
class PoseCameraView extends StatelessWidget {
  const PoseCameraView({required this.camera, required this.pose, super.key});

  final RecognitionCamera camera;
  final PoseFrame? pose;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: ValueListenableBuilder(
      valueListenable: camera.controller,
      builder: (context, controller, _) {
        if (controller == null || !controller.value.isInitialized) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: CameraPreview(controller, child: PoseOverlay(pose: pose)),
        );
      },
    ),
  );
}
