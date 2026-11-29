import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/models/session.dart';
import '../../../logic/providers.dart';
import 'sheet_utils.dart';

String joinLink(String code) => 'quickseek://join/$code';

Future<void> showQrSheet(BuildContext context, String code) =>
    showQsSheet<void>(context, builder: (_) => QrSheet(code: code));

class QrSheet extends ConsumerWidget {
  const QrSheet({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.qs;
    ref.listen(gameControllerProvider, (_, next) {
      if (next?.phase != SessionPhase.lobby) closeOwnSheet(context);
    });
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        QsSpace.screen,
        QsSpace.s,
        QsSpace.screen,
        QsSpace.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("REJOINS L'EXPÉDITION", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: QsSpace.l),
          QrImageView(
            data: joinLink(code),
            size: 220,
            backgroundColor: c.linen,
            semanticsLabel: "Code QR de l'expédition ${code.split('').join(' ')}",
            eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: c.bark),
            dataModuleStyle: QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: c.bark,
            ),
          ),
          const SizedBox(height: QsSpace.m),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(code, style: QsType.display(54, weight: 900, color: c.forest)),
          ),
        ],
      ),
    );
  }
}
