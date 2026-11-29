import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../theme/tokens.dart';
import 'qs_avatar.dart';

class QsPlayerRow extends StatelessWidget {
  const QsPlayerRow({
    super.key,
    required this.name,
    this.isHost = false,
    this.connected = true,
    this.isMe = false,
    this.onLongPress,
    this.trailing,
  });

  final String name;
  final bool isHost;
  final bool connected;
  final bool isMe;
  final VoidCallback? onLongPress;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final displayName = isMe ? S.current.you(name) : name;

    return InkWell(
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(QsRadii.small),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: QsSpace.s, horizontal: QsSpace.xs),
        child: Row(
          children: [
            QsAvatar(name: name, dimmed: !connected),
            const SizedBox(width: QsSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(color: connected ? c.bark : c.muted),
                  ),
                  if (!connected)
                    Text(S.current.disconnected, style: text.bodySmall?.copyWith(color: c.muted)),
                ],
              ),
            ),
            if (isHost) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: QsSpace.s, vertical: QsSpace.xs),
                decoration: BoxDecoration(
                  color: c.forest,
                  borderRadius: BorderRadius.circular(QsRadii.small),
                ),
                child: Text(S.current.guide, style: text.labelSmall?.copyWith(color: c.linen)),
              ),
              const SizedBox(width: QsSpace.s),
            ],
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: connected ? c.forest : c.kraft,
                shape: BoxShape.circle,
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: QsSpace.s), trailing!],
          ],
        ),
      ),
    );
  }
}
