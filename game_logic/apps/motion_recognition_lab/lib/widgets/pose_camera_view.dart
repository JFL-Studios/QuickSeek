import 'package:camera_frames/camera_frames.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motion_recognition/motion_recognition.dart';

/// Aperçu caméra avec le squelette [PoseOverlay] superposé dans le même
/// rectangle `AspectRatio(1 / controller.value.aspectRatio)`.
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
          child: AspectRatio(
            aspectRatio: 1 / controller.value.aspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(controller),
                PoseOverlay(pose: pose),
              ],
            ),
          ),
        );
      },
    ),
  );
}
