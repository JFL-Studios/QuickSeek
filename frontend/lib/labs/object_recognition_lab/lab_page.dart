import 'package:material_ui/material_ui.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import 'lab_controller.dart';
import 'widgets/camera_view.dart';
import 'widgets/controls_panel.dart';
import 'widgets/live_results_panel.dart';
import 'widgets/hold_upright_banner.dart';
import 'widgets/recognized_banner.dart';

/// Écran unique du labo : la caméra en haut, les résultats et réglages en bas.
class LabPage extends StatefulWidget {
  const LabPage({super.key});

  @override
  State<LabPage> createState() => _LabPageState();
}

class _LabPageState extends State<LabPage> with WidgetsBindingObserver {
  late Future<LabController> _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = LabController.create();
  }

  // iOS et Android exigent de libérer la caméra en arrière-plan.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _controller.then((controller) {
      if (state == AppLifecycleState.inactive) controller.pause();
      if (state == AppLifecycleState.resumed) controller.resume();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.then((controller) => controller.dispose());
    super.dispose();
  }

  void _retry() => setState(() => _controller = LabController.create());

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: FutureBuilder(
        future: _controller,
        builder: (context, snapshot) => switch (snapshot) {
          AsyncSnapshot(:final LabController data) => _LabView(data),
          AsyncSnapshot(:final Object error) => _StartupError(error, onRetry: _retry),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    ),
  );
}

class _LabView extends StatelessWidget {
  const _LabView(this.controller);

  final LabController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, controller.camera.isHeldCorrectly]),
    builder: (context, _) => Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              CameraView(
                camera: controller.camera,
                showAnalysisRegion: controller.target.modelId == imageNetModelId,
              ),
              if (controller.recognized case final recognized?)
                RecognizedBanner(
                  recognized: recognized,
                  timeToRecognize: controller.timeToRecognize,
                  onRestart: controller.restart,
                ),
              if (!controller.camera.isHeldCorrectly.value) const HoldUprightBanner(),
            ],
          ),
        ),
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.45,
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              ControlsPanel(controller: controller),
              const Divider(height: 24),
              LiveResultsPanel(controller: controller),
            ],
          ),
        ),
      ],
    ),
  );
}

class _StartupError extends StatelessWidget {
  const _StartupError(this.error, {required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48),
          const SizedBox(height: 12),
          Text('Démarrage impossible', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('$error', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    ),
  );
}
